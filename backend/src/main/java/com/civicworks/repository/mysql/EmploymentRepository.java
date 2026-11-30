package com.civicworks.repository.mysql;

import com.civicworks.model.mysql.Employment;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;
import java.util.List;

@Repository
public interface EmploymentRepository extends JpaRepository<Employment, Long> {
    List<Employment> findByEmployeeId(Long employeeId);

    List<Employment> findByEmployerId(Long employerId);
}
