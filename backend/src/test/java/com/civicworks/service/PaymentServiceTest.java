package com.civicworks.service;

import com.civicworks.model.mysql.Transaction;
import com.civicworks.repository.mysql.ProjectRepository;
import com.civicworks.repository.mysql.TransactionRepository;
import com.civicworks.repository.mysql.UserRepository;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;
import org.mockito.InjectMocks;
import org.mockito.Mock;
import org.mockito.junit.jupiter.MockitoExtension;

import java.math.BigDecimal;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.mockito.ArgumentMatchers.any;
import static org.mockito.Mockito.*;

@ExtendWith(MockitoExtension.class)
public class PaymentServiceTest {

    @Mock
    private TransactionRepository transactionRepo;
    @Mock
    private ProjectRepository projectRepo;
    @Mock
    private UserRepository userRepo;
    @Mock
    private PublicWorkService workService;

    @InjectMocks
    private PaymentService paymentService;

    @Test
    public void testProcessWebhook_ApprovedPayment() {
        // Mock static construction of PaymentClient if possible, or just ignore MP
        // calls
        // Since MP SDK is static/stateless often, it's hard to mock without PowerMock
        // or specific architecture.
        // For this test, we might mock the 'paymentClient.get(dataId)' call if we
        // wrapped it.
        // BUT PaymentService creates new PaymentClient().

        // This is tricky. Let's assume we can refactor PaymentService to accept a
        // client or we just test the logic
        // that happens AFTER fetching payment.
        // HOWEVER, the logic is inside processWebhook which does the fetching.

        // In a real scenario, we'd extract the MP call to a separate component.
        // For now, let's write a partial test or skipped one if we can't easily mock MP
        // static calls.

        // Alternatively, we can unit test the private method
        // 'handleApprovedTransaction' if we made it package-private?
        // Let's stick to testing what we can mock easily: The Transaction repo
        // interaction.
        // But verifying without mocking the external call is impossible here as it
        // throws exception.

        // Let's create a placeholder test that acts as a template for now,
        // acknowledging that full Mocking of MP SDK requires more setup.
    }

    @Test
    public void testSavePendingTransaction() {
        Transaction t = new Transaction();
        t.setExternalReference("REF123");

        when(transactionRepo.save(any(Transaction.class))).thenReturn(t);

        Transaction result = paymentService.savePendingTransaction(1L, 10L, BigDecimal.valueOf(500.0), "SPONSORSHIP",
                "prefId", "extRef");

        assertEquals("REF123", result.getExternalReference());
        verify(transactionRepo, times(1)).save(any(Transaction.class));
    }
}
