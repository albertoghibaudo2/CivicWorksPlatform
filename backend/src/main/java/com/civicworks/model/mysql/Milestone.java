package com.civicworks.model.mysql;

import jakarta.persistence.*;
import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Data;
import lombok.NoArgsConstructor;
import java.time.LocalDate;

@Entity
@Data
@NoArgsConstructor
@AllArgsConstructor
@Builder
@Table(name = "milestones")
public class Milestone {
    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "project_id", nullable = false)
    private PublicWorkProject project;

    private String name;
    private String description;

    // e.g. 20 for 20%, 50 for 50%, used to calculate total project completion
    private int percentage;

    // Escrow system - exact budget released upon completion
    @Column(precision = 19, scale = 4)
    private java.math.BigDecimal allocatedBudget;

    private LocalDate estimatedCompletionDate;
    private LocalDate actualCompletionDate;

    @Enumerated(EnumType.STRING)
    private MilestoneStatus status;

    public enum MilestoneStatus {
        PENDING, IN_PROGRESS, COMPLETED
    }
}
