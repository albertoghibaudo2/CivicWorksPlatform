package com.civicworks.service;

import com.civicworks.model.mysql.Milestone;
import com.civicworks.model.mysql.PublicWorkProject;
import com.civicworks.repository.mysql.MilestoneRepository;
import com.civicworks.repository.mysql.ProjectRepository;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.List;

@Service
public class MilestoneService {

    private final MilestoneRepository milestoneRepository;
    private final ProjectRepository projectRepository;
    private final com.civicworks.repository.mysql.UserRepository userRepository;

    public MilestoneService(MilestoneRepository milestoneRepository,
            ProjectRepository projectRepository,
            com.civicworks.repository.mysql.UserRepository userRepository) {
        this.milestoneRepository = milestoneRepository;
        this.projectRepository = projectRepository;
        this.userRepository = userRepository;
    }

    public List<Milestone> getMilestonesByProject(Long projectId) {
        return milestoneRepository.findByProjectId(projectId);
    }

    @Transactional
    public Milestone createMilestone(Long projectId, Milestone milestoneData) {
        PublicWorkProject project = projectRepository.findById(projectId)
                .orElseThrow(() -> new RuntimeException("Project not found"));

        Milestone milestone = Milestone.builder()
                .project(project)
                .name(milestoneData.getName())
                .description(milestoneData.getDescription())
                .percentage(milestoneData.getPercentage())
                .estimatedCompletionDate(milestoneData.getEstimatedCompletionDate())
                .status(Milestone.MilestoneStatus.PENDING)
                .build();

        return milestoneRepository.save(milestone);
    }

    @Transactional
    public Milestone completeMilestone(Long milestoneId) {
        Milestone m = milestoneRepository.findById(milestoneId)
                .orElseThrow(() -> new RuntimeException("Milestone not found"));

        // Escrow Release Execution
        if (m.getAllocatedBudget() != null && m.getAllocatedBudget().compareTo(java.math.BigDecimal.ZERO) > 0) {
            Long companyId = m.getProject().getExecutorCompanyId();
            if (companyId != null) {
                com.civicworks.model.mysql.User company = userRepository.findById(companyId).orElse(null);
                if (company != null) {
                    if (company.getWalletBalance() == null) {
                        company.setWalletBalance(java.math.BigDecimal.ZERO);
                    }
                    company.setWalletBalance(company.getWalletBalance().add(m.getAllocatedBudget()));
                    userRepository.save(company);
                }
            }
        }

        m.setStatus(Milestone.MilestoneStatus.COMPLETED);
        m.setActualCompletionDate(java.time.LocalDate.now());
        return milestoneRepository.save(m);
    }
}
