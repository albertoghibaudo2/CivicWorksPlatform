package com.civicworks.model.mysql;

import jakarta.persistence.*;
import lombok.Data;
import java.math.BigDecimal;
import java.time.LocalDateTime;

@Entity
@Table(name = "project_change_requests")
@Data
public class ProjectChangeRequest {
    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @Column(nullable = false)
    private Long projectId;

    private Long milestoneId; // Optional: if change is for a specific milestone

    @Enumerated(EnumType.STRING)
    private ChangeType type;

    private BigDecimal originalBudget;
    private BigDecimal proposedBudget;

    private LocalDateTime originalDate;
    private LocalDateTime proposedDate;

    @Column(columnDefinition = "TEXT")
    private String reason;

    @Enumerated(EnumType.STRING)
    private RequestStatus status = RequestStatus.PENDING;

    private int positiveVotes = 0;
    private int negativeVotes = 0;

    private LocalDateTime createdAt = LocalDateTime.now();

    public enum ChangeType {
        BUDGET, TIMELINE, BOTH
    }

    public enum RequestStatus {
        PENDING, APPROVED, REJECTED
    }
}
