package com.civicworks.model.mysql;

import jakarta.persistence.*;
import jakarta.validation.constraints.*;
import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Data;
import lombok.NoArgsConstructor;
import java.math.BigDecimal;
import java.time.LocalDateTime;
import java.util.ArrayList;
import java.util.List;

@Entity
@Data
@NoArgsConstructor
@AllArgsConstructor
@Builder
@Table(name = "users")
public class User {
    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @Column(unique = true)
    private String email;
    private String password;

    @NotBlank(message = "El nombre completo es obligatorio")
    private String fullName;

    @NotBlank(message = "El país es obligatorio")
    private String country;

    @NotBlank(message = "La provincia es obligatoria")
    private String province;

    @NotBlank(message = "La localidad es obligatoria")
    private String locality;

    @NotBlank(message = "El domicilio es obligatorio")
    private String address;
    private String floor;
    private String postalCode;
    private String phoneNumber;

    // Optional Profile Customization
    private String profileImageUrl;
    @Column(columnDefinition = "TEXT")
    private String bio;
    private String websiteOrSocialLink;

    // Security & Recovery
    private String securityQuestion;
    private String securityAnswer;

    @Enumerated(EnumType.STRING)
    private UserRole role;

    @Column(precision = 19, scale = 4)
    private BigDecimal walletBalance;

    @Builder.Default
    @ElementCollection
    private List<Long> teamMemberIds = new ArrayList<>();

    // Identity Verification (Shared)
    private String dni; // For CITIZEN
    private String cuit; // For COMPANY

    // For CITIZEN
    private java.time.LocalDate birthDate;
    private String profession;

    // For COMPANY
    private java.time.LocalDate foundationDate;
    private String industry;
    private String taxCategory;
    private Integer employeeCount;

    // Professional Profile
    @ManyToMany
    @JoinTable(name = "user_skills", joinColumns = @JoinColumn(name = "user_id"), inverseJoinColumns = @JoinColumn(name = "skill_id"))
    @Builder.Default
    private List<Skill> skills = new ArrayList<>();

    // Email Validation & Recovery
    @Builder.Default
    private LocalDateTime createdAt = LocalDateTime.now();
    @Builder.Default
    private LocalDateTime updatedAt = LocalDateTime.now();
    @Builder.Default
    private boolean isEmailVerified = false;
    private String verificationToken;

    public enum UserRole {
        CITIZEN, COMPANY
    }
}
