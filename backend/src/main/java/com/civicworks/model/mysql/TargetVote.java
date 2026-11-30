package com.civicworks.model.mysql;

import jakarta.persistence.*;
import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Data;
import lombok.NoArgsConstructor;

@Entity
@Data
@NoArgsConstructor
@AllArgsConstructor
@Builder
@Table(name = "target_votes", uniqueConstraints = {
        @UniqueConstraint(columnNames = { "userId", "targetType", "targetId" })
})
public class TargetVote {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    private Long userId;

    @Enumerated(EnumType.STRING)
    private VoteTarget targetType;

    private Long targetId;

    private boolean positive;

    private Long timestamp;

    public enum VoteTarget {
        MILESTONE, CHANGE_REQUEST
    }
}
