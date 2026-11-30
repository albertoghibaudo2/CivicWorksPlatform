package com.civicworks.repository.mysql;

import com.civicworks.model.mysql.PublicWorkProject;
import org.springframework.data.jpa.repository.JpaRepository;
import java.util.List;

public interface ProjectRepository extends JpaRepository<PublicWorkProject, Long> {
    List<PublicWorkProject> findByProposerId(Long proposerId);

    List<PublicWorkProject> findByTitleContainingIgnoreCaseOrZoneContainingIgnoreCase(String title, String zone);

    @org.springframework.data.jpa.repository.Query(value = "SELECT p.id FROM projects p WHERE p.latitude IS NOT NULL AND p.longitude IS NOT NULL " +
            "AND ST_Distance_Sphere(POINT(p.longitude, p.latitude), POINT(:lon, :lat)) <= :radiusMeters " +
            "ORDER BY ST_Distance_Sphere(POINT(p.longitude, p.latitude), POINT(:lon, :lat)) ASC",
            nativeQuery = true)
    java.util.List<Long> findIdsWithin(@org.springframework.data.repository.query.Param("lat") double lat,
                                       @org.springframework.data.repository.query.Param("lon") double lon,
                                       @org.springframework.data.repository.query.Param("radiusMeters") double radiusMeters);
}
