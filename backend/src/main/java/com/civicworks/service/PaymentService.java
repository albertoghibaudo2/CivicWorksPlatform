package com.civicworks.service;

import com.civicworks.model.mysql.PublicWorkProject;
import com.civicworks.model.mysql.Transaction;
import com.civicworks.model.mysql.Vote;
import com.civicworks.repository.mysql.ProjectRepository;
import com.civicworks.repository.mysql.TransactionRepository;
import com.civicworks.repository.mysql.UserRepository;
import com.civicworks.repository.mysql.VoteRepository;
import com.mercadopago.MercadoPagoConfig;
import com.mercadopago.client.preference.*;
import com.mercadopago.resources.preference.Preference;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.stereotype.Service;

import java.math.BigDecimal;
import java.util.ArrayList;
import java.util.List;

@Service
public class PaymentService {
    @Autowired
    private TransactionRepository txRepo;
    @Autowired
    private ProjectRepository projectRepo;
    @Autowired
    private UserRepository userRepo;
    @Autowired
    private VoteRepository voteRepo; // To record sponsorship vote if payment is for sponsorship

    @Value("${mp.access.token}")
    private String mpAccessToken;

    // Initialize MP Config (could be done in a @PostConstruct or separate config)
    private void init() {
        if (MercadoPagoConfig.getAccessToken() == null || MercadoPagoConfig.getAccessToken().isEmpty()) {
            MercadoPagoConfig.setAccessToken(mpAccessToken);
        }
    }

    public String createPreference(Long projectId, Long userId, BigDecimal amount, String type) {
        init();

        PublicWorkProject project = projectRepo.findById(projectId)
                .orElseThrow(() -> new RuntimeException("Proyecto no encontrado"));
        userRepo.findById(userId).orElseThrow(() -> new RuntimeException("Usuario no encontrado"));

        try {
            PreferenceItemRequest itemRequest = PreferenceItemRequest.builder()
                    .title(type + ": " + project.getTitle())
                    .description("Contribución para obra pública: " + project.getTitle())
                    .pictureUrl("https://civicworks.com/logo.png")
                    .categoryId("donations")
                    .quantity(1)
                    .currencyId("ARS")
                    .unitPrice(amount)
                    .build();

            List<PreferenceItemRequest> items = new ArrayList<>();
            items.add(itemRequest);

            // Webhooks logic: For localhost demo, we might rely on return url or external
            // webhook receiver.
            // But we'll set backUrls to redirect user back to app (deep link)
            PreferenceBackUrlsRequest backUrls = PreferenceBackUrlsRequest.builder()
                    .success("civicworks://payment/success")
                    .pending("civicworks://payment/pending")
                    .failure("civicworks://payment/failure")
                    .build();

            PreferenceRequest preferenceRequest = PreferenceRequest.builder()
                    .items(items)
                    .backUrls(backUrls)
                    .autoReturn("approved")
                    .externalReference(projectId + "_" + userId + "_" + System.currentTimeMillis())
                    .build();

            PreferenceClient client = new PreferenceClient();
            Preference preference = client.create(preferenceRequest);

            // Save Pending Transaction
            savePendingTransaction(userId, projectId, amount, type, preference.getId(),
                    preference.getExternalReference());

            // Sandbox Init Point for testing, Regular Init Point for prod
            // Using sandbox for safety in this demo context if token is test
            return preference.getInitPoint();

        } catch (Exception e) {
            e.printStackTrace();
            throw new RuntimeException("Error al crear preferencia MP: " + e.getMessage());
        }
    }

    public Transaction savePendingTransaction(Long userId, Long projectId, BigDecimal amount, String type,
            String prefId, String extRef) {
        Transaction tx = new Transaction();
        tx.setUserId(userId);
        tx.setProjectId(projectId);
        tx.setAmount(amount);
        tx.setType(type);
        tx.setPreferenceId(prefId);
        tx.setExternalReference(extRef);
        tx.setStatus("PENDING");
        return txRepo.save(tx);
    }

    // Call this via Webhook or Manual Verify Endpoint
    public void processPaymentSuccess(String preferenceId, String paymentId) {
        Transaction tx = txRepo.findByPreferenceId(preferenceId)
                .orElseThrow(() -> new RuntimeException("Tx no encontrada"));

        if (!"APPROVED".equals(tx.getStatus())) {
            tx.setStatus("APPROVED");
            tx.setMpPaymentId(paymentId);
            tx.setUpdatedAt(java.time.LocalDateTime.now());
            txRepo.save(tx);

            // Update Project Logic
            PublicWorkProject project = projectRepo.findById(tx.getProjectId()).orElseThrow();

            if (project.getBudgetCollected() == null)
                project.setBudgetCollected(BigDecimal.ZERO);
            project.setBudgetCollected(project.getBudgetCollected().add(tx.getAmount()));

            // If it's a "SPONSORSHIP", we should also add a record in Vote table if not
            // exists
            if ("SPONSORSHIP".equals(tx.getType())) {
                // Check if already sponsor
                if (voteRepo
                        .findByUserIdAndProjectIdAndType(tx.getUserId(), tx.getProjectId(), Vote.VoteType.SPONSORSHIP)
                        .isEmpty()) {
                    Vote sponsorship = new Vote();
                    sponsorship.setUserId(tx.getUserId());
                    sponsorship.setProjectId(tx.getProjectId());
                    sponsorship.setType(Vote.VoteType.SPONSORSHIP);
                    sponsorship.setTimestamp(System.currentTimeMillis());
                    voteRepo.save(sponsorship);
                }
            }

            projectRepo.save(project);
        }
    }

    // Webhook Handler
    public void processWebhook(String type, String dataId) {
        if (!"payment".equals(type) || dataId == null)
            return;

        try {
            com.mercadopago.client.payment.PaymentClient client = new com.mercadopago.client.payment.PaymentClient();
            com.mercadopago.resources.payment.Payment payment = client.get(Long.parseLong(dataId));

            if ("approved".equals(payment.getStatus())) {
                String extRef = payment.getExternalReference();
                if (extRef == null)
                    return;

                Transaction tx = txRepo.findByExternalReference(extRef).orElse(null);
                if (tx == null)
                    return; // Or log error

                if (!"APPROVED".equals(tx.getStatus())) {
                    tx.setStatus("APPROVED");
                    tx.setMpPaymentId(dataId);
                    tx.setUpdatedAt(java.time.LocalDateTime.now());
                    txRepo.save(tx);

                    // Update Project Budget
                    PublicWorkProject project = projectRepo.findById(tx.getProjectId()).orElseThrow();
                    if (project.getBudgetCollected() == null)
                        project.setBudgetCollected(BigDecimal.ZERO);
                    project.setBudgetCollected(project.getBudgetCollected().add(tx.getAmount()));

                    // Record Sponsorship Vote if needed
                    if ("SPONSORSHIP".equals(tx.getType())) {
                        if (voteRepo.findByUserIdAndProjectIdAndType(tx.getUserId(), tx.getProjectId(),
                                Vote.VoteType.SPONSORSHIP).isEmpty()) {
                            Vote sponsorship = new Vote();
                            sponsorship.setUserId(tx.getUserId());
                            sponsorship.setProjectId(tx.getProjectId());
                            sponsorship.setType(Vote.VoteType.SPONSORSHIP);
                            sponsorship.setTimestamp(System.currentTimeMillis());
                            voteRepo.save(sponsorship);
                        }
                    }
                    projectRepo.save(project);
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
            // Log error
        }
    }
}
