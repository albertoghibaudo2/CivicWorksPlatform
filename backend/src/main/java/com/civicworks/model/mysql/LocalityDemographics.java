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
@Table(name = "locality_demographics", indexes = {
        @Index(name = "idx_locality_city", columnList = "city_name"),
        @Index(name = "idx_locality_province_city", columnList = "province_name, city_name")
})
public class LocalityDemographics {
    @Id
    private String codgl; // Official code from INDEC

    @Column(name = "province_name")
    private String provinceName;

    @Column(name = "city_name")
    private String cityName;

    @Column(name = "total_population")
    private int totalPopulation;

    @Column(name = "housing_units")
    private int housingUnits;

    // Percentage needed for project approval (e.g., 5% of total population)
    @Column(columnDefinition = "DOUBLE DEFAULT 0.05")
    private double approvalThreshold;
}
