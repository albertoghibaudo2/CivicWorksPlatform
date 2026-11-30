package com.civicworks.model.mysql;

import jakarta.persistence.*;
import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Data;
import lombok.NoArgsConstructor;
import java.math.BigDecimal;
import java.time.LocalDateTime;

@Entity
@Data
@NoArgsConstructor
@AllArgsConstructor
@Builder
@Table(name = "proposal_milestones")
public class ProposalMilestone {
    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "proposal_id", nullable = false)
    @com.fasterxml.jackson.annotation.JsonBackReference
    private BudgetProposal proposal;

    private String name;
    private String description;

    @Column(precision = 19, scale = 4)
    private BigDecimal amount;

    private int durationDays;

    private String attachmentUrl;

    @Enumerated(EnumType.STRING)
    @Builder.Default
    private MilestoneStatus status = MilestoneStatus.PENDING;

    private LocalDateTime completionDate;
    private String evidenceUrl;

    private int positiveVotes;
    private int negativeVotes;

    public enum MilestoneStatus {
        PENDING, IN_PROGRESS, COMPLETED, VALIDATING, VALIDATED
    }
}
