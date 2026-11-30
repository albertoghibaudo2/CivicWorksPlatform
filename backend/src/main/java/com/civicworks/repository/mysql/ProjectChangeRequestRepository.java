package com.civicworks.repository.mysql;

import com.civicworks.model.mysql.ProjectChangeRequest;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;
import java.util.List;

@Repository
public interface ProjectChangeRequestRepository extends JpaRepository<ProjectChangeRequest, Long> {
    List<ProjectChangeRequest> findByProjectId(Long projectId);

    List<ProjectChangeRequest> findByProjectIdAndStatus(Long projectId, ProjectChangeRequest.RequestStatus status);
}
