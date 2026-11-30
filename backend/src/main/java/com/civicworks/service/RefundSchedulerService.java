package com.civicworks.service;

import com.civicworks.model.mysql.Investment;
import com.civicworks.model.mysql.PublicWorkProject;
import com.civicworks.model.mysql.User;
import com.civicworks.repository.mysql.InvestmentRepository;
import com.civicworks.repository.mysql.ProjectRepository;
import com.civicworks.repository.mysql.UserRepository;
import org.springframework.scheduling.annotation.Scheduled;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.LocalDateTime;
import java.util.List;

@Service
public class RefundSchedulerService {

    private final ProjectRepository projectRepository;
    private final InvestmentRepository investmentRepository;
    private final UserRepository userRepository;

    public RefundSchedulerService(ProjectRepository projectRepository,
            InvestmentRepository investmentRepository,
            UserRepository userRepository) {
        this.projectRepository = projectRepository;
        this.investmentRepository = investmentRepository;
        this.userRepository = userRepository;
    }

    // Runs every day at Midnight
    @Scheduled(cron = "0 0 0 * * ?")
    @Transactional
    public void processRefundsForExpiredProjects() {
        System.out.println("Starting Escrow Refund Process...");
        List<PublicWorkProject> expiredProjects = projectRepository.findAll().stream()
                .filter(p -> p.getStatus() == PublicWorkProject.ProjectStatus.FUNDING)
                .filter(p -> p.getExpirationDate() != null && p.getExpirationDate().isBefore(LocalDateTime.now()))
                .filter(p -> p.getBudgetCollected().compareTo(p.getBudgetRequired()) < 0)
                .toList();

        for (PublicWorkProject project : expiredProjects) {
            project.setStatus(PublicWorkProject.ProjectStatus.REJECTED);
            projectRepository.save(project);

            List<Investment> investments = investmentRepository.findByProjectIdAndRefundedFalse(project.getId());
            for (Investment inv : investments) {
                User backer = userRepository.findById(inv.getUserId()).orElse(null);
                if (backer != null) {
                    backer.setWalletBalance(backer.getWalletBalance().add(inv.getAmount()));
                    userRepository.save(backer);
                    inv.setRefunded(true);
                    investmentRepository.save(inv);
                }
            }
        }
    }
}
