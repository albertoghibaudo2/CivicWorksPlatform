package com.civicworks.dto;

import com.civicworks.model.mysql.PublicWorkProject;
import jakarta.validation.constraints.*;
import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Data;
import lombok.NoArgsConstructor;
import java.math.BigDecimal;
import java.time.LocalDateTime;

@Data
@NoArgsConstructor
@AllArgsConstructor
@Builder
public class ProjectDTO {
    private Long id;

    @NotBlank(message = "El tÃ­tulo es obligatorio")
    @Size(max = 100, message = "El tÃ­tulo es demasiado largo")
    private String title;

    @NotBlank(message = "La descripciÃ³n es obligatoria")
    @Size(max = 2000, message = "La descripciÃ³n es demasiado larga")
    private String description;

    @NotNull(message = "La latitud es obligatoria")
    private Double latitude;

    @NotNull(message = "La longitud es obligatoria")
    private Double longitude;

    private PublicWorkProject.ProjectScope scope;

    @NotBlank(message = "El paÃ­s es obligatorio")
    private String country;

    @NotBlank(message = "La zona/localidad es obligatoria")
    private String zone;

    private BigDecimal budgetRequired;
    private BigDecimal budgetCollected;
    private int approvalVotes;
    private Long executorCompanyId;
    private Long winningProposalId;
    private Integer currentMilestoneIndex;
    private int validationPositiveVotes;
    private int validationNegativeVotes;
    private Long proposerId;
    private PublicWorkProject.ProjectStatus status;
    private int sponsorsCount;
    private LocalDateTime createdAt;
    private java.util.List<String> tags;

    // Census context
    private long targetPopulation;
    private long targetVotes;

    // Convert Entity to DTO
    public static ProjectDTO fromEntity(PublicWorkProject p) {
        ProjectDTO dto = new ProjectDTO();
        dto.setId(p.getId());
        dto.setTitle(p.getTitle());
        dto.setDescription(p.getDescription());
        dto.setLatitude(p.getLatitude());
        dto.setLongitude(p.getLongitude());
        dto.setScope(p.getScope());
        dto.setCountry(p.getCountry());
        dto.setZone(p.getZone());
        dto.setBudgetRequired(p.getBudgetRequired());
        dto.setBudgetCollected(p.getBudgetCollected());
        dto.setApprovalVotes(p.getApprovalVotes());
        dto.setExecutorCompanyId(p.getExecutorCompanyId());
        dto.setWinningProposalId(p.getWinningProposalId());
        dto.setCurrentMilestoneIndex(p.getCurrentMilestoneIndex());
        dto.setValidationPositiveVotes(p.getValidationPositiveVotes());
        dto.setValidationNegativeVotes(p.getValidationNegativeVotes());
        dto.setProposerId(p.getProposerId());
        dto.setStatus(p.getStatus());
        dto.setSponsorsCount(p.getSponsorsCount());
        dto.setCreatedAt(p.getCreatedAt());
        dto.setTags(p.getTags());
        return dto;
    }

    public static ProjectDTO fromEntity(PublicWorkProject p, long targetPopulation, long targetVotes) {
        ProjectDTO dto = fromEntity(p);
        dto.setTargetPopulation(targetPopulation);
        dto.setTargetVotes(targetVotes);
        return dto;
    }

    // Convert DTO to Entity (for creation)
    public PublicWorkProject toEntity() {
        PublicWorkProject p = new PublicWorkProject();
        p.setId(this.id);
        p.setTitle(this.title);
        p.setDescription(this.description);
        p.setLatitude(this.latitude);
        p.setLongitude(this.longitude);
        p.setScope(this.scope);
        p.setCountry(this.country);
        p.setZone(this.zone);
        p.setBudgetRequired(this.budgetRequired);
        p.setCurrentMilestoneIndex(this.currentMilestoneIndex);
        // Defaults
        if (this.budgetCollected != null)
            p.setBudgetCollected(this.budgetCollected);
        else
            p.setBudgetCollected(BigDecimal.ZERO);

        p.setProposerId(this.proposerId);
        p.setTags(this.tags);
        return p;
    }
}
