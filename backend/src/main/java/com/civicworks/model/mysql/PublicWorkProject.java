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
@Table(name = "projects", indexes = {
        @Index(name = "idx_projects_proposer", columnList = "proposer_id"),
        @Index(name = "idx_projects_zone", columnList = "zone"),
        @Index(name = "idx_projects_status", columnList = "status"),
        @Index(name = "idx_projects_scope", columnList = "scope"),
        @Index(name = "idx_projects_country", columnList = "country"),
        @Index(name = "idx_projects_created_at", columnList = "created_at"),
        @Index(name = "idx_projects_status_created", columnList = "status, created_at"),
        @Index(name = "idx_projects_feed", columnList = "status, scope, country, created_at")
})
public class PublicWorkProject {
    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;
    private String title;
    @Column(length = 2000)
    private String description;

    private Double latitude;
    private Double longitude;

    @Enumerated(EnumType.STRING)
    private ProjectScope scope;

    private String country;
    private String zone;

    @Column(name = "budget_required", precision = 19, scale = 4)
    private BigDecimal budgetRequired;
    @Column(name = "budget_collected", precision = 19, scale = 4)
    private BigDecimal budgetCollected;

    @Column(name = "approval_votes")
    private int approvalVotes;

    @Column(name = "executor_company_id")
    private Long executorCompanyId;
    @Column(name = "winning_proposal_id")
    private Long winningProposalId;
    @Column(name = "current_milestone_index")
    private Integer currentMilestoneIndex; // Track which hito is being worked on

    // Validation Phase Counters
    @Column(name = "validation_positive_votes")
    private int validationPositiveVotes;
    @Column(name = "validation_negative_votes")
    private int validationNegativeVotes;

    @Column(name = "proposer_id")
    private Long proposerId;

    @Enumerated(EnumType.STRING)
    private ProjectStatus status;
    @Column(name = "created_at")
    private LocalDateTime createdAt;
    @Column(name = "expiration_date")
    private LocalDateTime expirationDate;

    // Sponsorship
    @Column(name = "sponsors_count")
    private int sponsorsCount;

    @ElementCollection
    private java.util.List<String> tags;

    public enum ProjectStatus {
        PROPOSED, FUNDING, IN_PROGRESS, VALIDATION_PHASE, COMPLETED, REJECTED, CLOSED
    }

    public enum ProjectScope {
        LOCAL, PROVINCIAL, NATIONAL
    }
}
