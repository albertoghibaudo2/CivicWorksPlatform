package com.civicworks.repository.mysql;

import com.civicworks.model.mysql.Transaction;
import org.springframework.data.jpa.repository.JpaRepository;
import java.util.List;
import java.util.Optional;

public interface TransactionRepository extends JpaRepository<Transaction, Long> {
    List<Transaction> findByUserId(Long userId);

    List<Transaction> findByProjectId(Long projectId);

    Optional<Transaction> findByPreferenceId(String preferenceId);

    Optional<Transaction> findByExternalReference(String externalReference);
}
