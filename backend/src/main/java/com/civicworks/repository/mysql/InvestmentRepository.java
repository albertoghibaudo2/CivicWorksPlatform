package com.civicworks.repository.mysql;

import com.civicworks.model.mysql.Investment;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

import java.util.List;

@Repository
public interface InvestmentRepository extends JpaRepository<Investment, Long> {
    List<Investment> findByProjectId(Long projectId);

    List<Investment> findByProjectIdAndRefundedFalse(Long projectId);
}
