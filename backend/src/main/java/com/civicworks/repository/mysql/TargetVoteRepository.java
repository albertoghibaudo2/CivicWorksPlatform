package com.civicworks.repository.mysql;

import com.civicworks.model.mysql.TargetVote;
import org.springframework.data.jpa.repository.JpaRepository;

import java.util.Optional;

public interface TargetVoteRepository extends JpaRepository<TargetVote, Long> {
    boolean existsByUserIdAndTargetTypeAndTargetId(Long userId, TargetVote.VoteTarget targetType, Long targetId);
}
