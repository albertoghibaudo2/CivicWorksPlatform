package com.civicworks.repository.mysql;

import com.civicworks.model.mysql.LocalityDemographics;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;
import java.util.Optional;

import org.springframework.data.jpa.repository.Query;
import java.util.List;

@Repository
public interface LocalityDemographicsRepository extends JpaRepository<LocalityDemographics, String> {
    Optional<LocalityDemographics> findByCityNameContainingIgnoreCase(String cityName);
    
    // Nota: Mapeo explícito para evitar inferencia automática de Spring Data JPA (que falla al buscar propiedad 'name')

    // Mapeo explícito para evitar inferencia automática de Spring Data JPA (que falla al buscar propiedad 'name')
    @org.springframework.data.jpa.repository.Query(value = 
        "SELECT * FROM locality_demographics WHERE LOWER(city_name) LIKE LOWER(?) LIMIT 1", 
        nativeQuery = true)
    Optional<LocalityDemographics> findLocalityByName(String cityName);
    @Query("SELECT DISTINCT d.provinceName FROM LocalityDemographics d ORDER BY d.provinceName")
    List<String> findDistinctProvinces();

    List<LocalityDemographics> findByProvinceNameOrderByCityNameAsc(String provinceName);
}
