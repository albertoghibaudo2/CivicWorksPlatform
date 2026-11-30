package com.civicworks.service;

import com.civicworks.model.mysql.BudgetProposal;
import com.civicworks.model.mysql.ProposalMilestone;
import com.civicworks.model.mysql.PublicWorkProject;
import com.civicworks.model.mysql.TargetVote;
import com.civicworks.model.mysql.User;
import com.civicworks.model.mysql.Vote;
import com.civicworks.repository.mysql.BudgetProposalRepository;
import com.civicworks.repository.mysql.ProjectRepository;
import com.civicworks.repository.mysql.UserRepository;
import com.civicworks.repository.mysql.VoteRepository;
import com.civicworks.repository.mysql.ProposalMilestoneRepository;
import com.civicworks.repository.mysql.ProjectChangeRequestRepository;
import com.civicworks.model.mysql.ProjectChangeRequest;
import com.civicworks.model.redis.SocialPost;
import com.civicworks.repository.redis.SocialPostRepository;
import com.civicworks.model.elasticsearch.ProjectSearchModel;
import com.civicworks.exception.OwnershipDeniedException;
import jakarta.transaction.Transactional;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import java.math.BigDecimal;
import java.time.LocalDateTime;
import java.util.List;
import java.util.Optional;

@Service
public class PublicWorkService {
    @Autowired
    private ProjectRepository projectRepo;
    @Autowired
    private UserRepository userRepo;
    @Autowired
    private VoteRepository voteRepo;

    private com.civicworks.repository.mysql.TargetVoteRepository targetVoteRepo;
    @Autowired
    private BudgetProposalRepository budgetRepo;
    @Autowired
    private SocialPostRepository postRepo;
    @Autowired
    private ProjectEventProducer eventProducer;
    @Autowired
    private org.springframework.data.elasticsearch.core.ElasticsearchOperations esOps;
    @Autowired
    private com.civicworks.repository.mysql.LocalityDemographicsRepository demographicsRepo;
    @Autowired
    private ProposalMilestoneRepository milestoneRepo;
    @Autowired
    private ProjectChangeRequestRepository changeRequestRepo;

    public PublicWorkProject proposeProject(PublicWorkProject project) {
        project.setStatus(PublicWorkProject.ProjectStatus.PROPOSED); // Start directly as PROPOSED
        project.setSponsorsCount(1); // The proposer is the first sponsor
        project.setBudgetCollected(BigDecimal.ZERO);
        project.setApprovalVotes(0);
        project.setValidationPositiveVotes(0);
        project.setValidationNegativeVotes(0);
        project.setCreatedAt(LocalDateTime.now());
        PublicWorkProject saved = projectRepo.save(project);
        eventProducer.sendProjectEvent(saved);
        return saved;
    }

    @Transactional
    public String sponsorProject(Long userId, Long projectId) {
        PublicWorkProject project = projectRepo.findById(projectId).orElseThrow();
        // Projects are always in PROPOSED (voting) or beyond, sponsorship is just
        // support

        Optional<Vote> existing = voteRepo.findByUserIdAndProjectIdAndType(userId, projectId,
                Vote.VoteType.SPONSORSHIP);
        if (existing.isPresent())
            throw new RuntimeException("Ya has votado para apoyar este proyecto.");

        Vote v = new Vote();
        v.setUserId(userId);
        v.setProjectId(projectId);
        v.setType(Vote.VoteType.SPONSORSHIP);
        voteRepo.save(v);

        project.setSponsorsCount(project.getSponsorsCount() + 1);
        projectRepo.save(project);
        eventProducer.sendProjectEvent(project);
        return "Patrocinio registrado con éxito.";
    }

    public List<PublicWorkProject> getAllProjects() {
        return projectRepo.findAll();
    }

    public List<PublicWorkProject> getProjectsByProposer(Long proposerId) {
        return projectRepo.findByProposerId(proposerId);
    }

    @io.github.resilience4j.circuitbreaker.annotation.CircuitBreaker(name = "searchService", fallbackMethod = "fallbackSearch")
    public List<PublicWorkProject> searchProjects(String query) {
        // Search in Elasticsearch instead of MySQL
        org.springframework.data.elasticsearch.client.elc.NativeQuery nativeQuery = org.springframework.data.elasticsearch.client.elc.NativeQuery
                .builder()
                .withQuery(q -> q.multiMatch(m -> m.fields("title", "description").query(query)))
                .build();

        List<String> ids = esOps.search(nativeQuery, ProjectSearchModel.class)
                .stream()
                .map(hit -> hit.getContent().getId())
                .toList();

        return projectRepo.findAllById(ids.stream().map(Long::valueOf).toList());
    }

    public List<PublicWorkProject> fallbackSearch(String query, Throwable t) {
        System.err.println("Elasticsearch search failed, using MySQL fallback: " + t.getMessage());
        return projectRepo.findByTitleContainingIgnoreCaseOrZoneContainingIgnoreCase(query, query);
    }

    @io.github.resilience4j.circuitbreaker.annotation.CircuitBreaker(name = "searchService", fallbackMethod = "fallbackGeoSearch")
    public List<PublicWorkProject> geoSearch(double lat, double lon, double radiusKm) {
        org.springframework.data.elasticsearch.client.elc.NativeQuery query = org.springframework.data.elasticsearch.client.elc.NativeQuery
                .builder()
                .withFilter(f -> f.geoDistance(g -> g.field("location").distance(radiusKm + "km")
                        .location(l -> l.latlon(ll -> ll.lat(lat).lon(lon)))))
                .build();

        List<String> ids = esOps.search(query, ProjectSearchModel.class)
                .stream()
                .map(hit -> hit.getContent().getId())
                .toList();

        return projectRepo.findAllById(ids.stream().map(Long::valueOf).toList());
    }

    public List<PublicWorkProject> fallbackGeoSearch(double lat, double lon, double radiusKm, Throwable t) {
        System.err.println("Elasticsearch geo-search failed, using MySQL fallback: " + t.getMessage());
        List<Long> ids = projectRepo.findIdsWithin(lat, lon, radiusKm * 1000.0);
        return projectRepo.findAllById(ids);
    }

    // Búsqueda nativa explícita para evitar inferencia automática de Spring Data JPA (que falla al buscar propiedad 'name')
    private Optional<com.civicworks.model.mysql.LocalityDemographics> findLocality(String cityName) {
        if (cityName == null) {
            return java.util.Optional.empty();
        }
        // Búsqueda por igualdad exacta en city_name
        Optional<com.civicworks.model.mysql.LocalityDemographics> byCity = demographicsRepo.findLocalityByName(cityName.trim());
        if (byCity.isPresent()) {
            return byCity;
        }
        // Fallback: búsqueda por "contiene" de ciudad o provincia
        return demographicsRepo.findByCityNameContainingIgnoreCase(cityName.trim());
    }
    @Transactional
    public String voteForBudgetProposal(Long userId, Long proposalId) {
        User user = userRepo.findById(userId).orElseThrow(() -> new RuntimeException("Usuario no encontrado"));
        if (user.getRole() == User.UserRole.COMPANY)
            throw new RuntimeException("Las empresas no pueden votar en los proyectos.");

        BudgetProposal proposal = budgetRepo.findById(proposalId)
                .orElseThrow(() -> new RuntimeException("Propuesta no encontrada"));
        PublicWorkProject project = projectRepo.findById(proposal.getProjectId()).orElseThrow();

        if (project.getStatus() != PublicWorkProject.ProjectStatus.PROPOSED) {
            throw new RuntimeException("El proyecto no estÃ¡ en fase de votaciÃ³n.");
        }

        if (project.getScope() == PublicWorkProject.ProjectScope.LOCAL) {
            if (!project.getZone().equalsIgnoreCase(user.getLocality())) {
                throw new RuntimeException("Solo residentes de " + project.getZone() + " pueden votar.");
            }
        }

        // Use Type PROPOSAL
        Optional<Vote> existingVoteOpt = voteRepo.findByUserIdAndProjectIdAndType(userId, project.getId(),
                Vote.VoteType.PROPOSAL);

        if (existingVoteOpt.isPresent()) {
            Vote existingVote = existingVoteOpt.get();
            if (existingVote.getBudgetProposalId() != null && existingVote.getBudgetProposalId().equals(proposalId)) {
                throw new RuntimeException("Ya votaste por esta propuesta.");
            }
            if (existingVote.getBudgetProposalId() != null) {
                BudgetProposal oldProp = budgetRepo.findById(existingVote.getBudgetProposalId()).orElse(null);
                if (oldProp != null) {
                    oldProp.setVotes(oldProp.getVotes() - 1);
                    budgetRepo.save(oldProp);
                }
            }
            existingVote.setBudgetProposalId(proposalId);
            voteRepo.save(existingVote);
        } else {
            Vote newVote = new Vote();
            newVote.setUserId(userId);
            newVote.setProjectId(project.getId());
            newVote.setType(Vote.VoteType.PROPOSAL);
            newVote.setBudgetProposalId(proposalId);
            voteRepo.save(newVote);
            project.setApprovalVotes(project.getApprovalVotes() + 1);
        }

        proposal.setVotes(proposal.getVotes() + 1);
        budgetRepo.save(proposal);

        // Dynamic threshold check (e.g. 5% of TOTAL population for visibility/interest,
        // 80% of actual citizen votes for fast-track)
        long totalCitizens = findLocality(project.getZone())
                .map(d -> (long) d.getTotalPopulation())
                .orElseGet(() -> userRepo.countByLocalityAndRole(project.getZone(), User.UserRole.CITIZEN));

        if (totalCitizens > 0) {
            double percentage = (double) proposal.getVotes() / totalCitizens;
            if (percentage >= 0.05) { // Adjusted to 5% as a more realistic approval target via 2022 Census data
                project.setStatus(PublicWorkProject.ProjectStatus.IN_PROGRESS);
                project.setExecutorCompanyId(proposal.getCompanyId());
                project.setWinningProposalId(proposal.getId());
                project.setCurrentMilestoneIndex(0); // Start with first hito

                // Set initial budget target to the first milestone
                if (proposal.getMilestones() != null && !proposal.getMilestones().isEmpty()) {
                    ProposalMilestone first = proposal.getMilestones().get(0);
                    first.setStatus(ProposalMilestone.MilestoneStatus.IN_PROGRESS);
                    project.setBudgetRequired(first.getAmount());
                    milestoneRepo.save(first);
                } else {
                    project.setBudgetRequired(proposal.getAmount());
                }

                projectRepo.save(project);
                eventProducer.sendProjectEvent(project);
                return "Â¡Contrato Inteligente Iniciado! La propuesta ha superado el 5% de la poblaciÃ³n.";
            }
        }
        projectRepo.save(project);
        eventProducer.sendProjectEvent(project);
        return "Voto registrado. Progreso: " + proposal.getVotes() + "/" + (long) (totalCitizens * 0.05)
                + " necesarios (5% poblaciÃ³n).";
    }

    // --- MILESTONE MANAGEMENT METHODS ---

    @Transactional
    public String markMilestoneComplete(Long milestoneId, Long companyId, String evidenceUrl) {
        ProposalMilestone m = milestoneRepo.findById(milestoneId)
                .orElseThrow(() -> new RuntimeException("Hito no encontrado"));
        BudgetProposal p = m.getProposal();
        PublicWorkProject proj = projectRepo.findById(p.getProjectId()).orElseThrow();

        if (!proj.getExecutorCompanyId().equals(companyId))
            throw new RuntimeException("No eres la empresa ejecutora.");

        m.setStatus(ProposalMilestone.MilestoneStatus.VALIDATING);
        m.setEvidenceUrl(evidenceUrl);
        m.setCompletionDate(LocalDateTime.now());
        milestoneRepo.save(m);

        // Notify in chat
        SocialPost post = SocialPost.builder()
                .projectId(proj.getId())
                .authorId(companyId)
                .authorName(p.getCompanyName())
                .content("He finalizado el hito: " + m.getName() + ". Por favor, vecinos, validen la obra.")
                .timestamp(System.currentTimeMillis())
                .channel("LOCAL")
                .milestoneId(milestoneId)
                .mediaType(SocialPost.MediaType.TEXT)
                .build();
        postRepo.save(post);

        return "Hito marcado como completado. Esperando validaciÃ³n ciudadana.";
    }

    @Transactional
    public String voteMilestoneValidation(Long userId, Long milestoneId, boolean positive) {
        User user = userRepo.findById(userId).orElseThrow();
        ProposalMilestone m = milestoneRepo.findById(milestoneId).orElseThrow();
        BudgetProposal prop = m.getProposal();
        PublicWorkProject project = projectRepo.findById(prop.getProjectId()).orElseThrow();

        if (user.getRole() == User.UserRole.COMPANY)
            throw new RuntimeException("Empresas no pueden validar obras.");

        // Geofencing
        if (project.getScope() == PublicWorkProject.ProjectScope.LOCAL
                && !project.getZone().equalsIgnoreCase(user.getLocality())) {
            throw new RuntimeException("Solo residentes locales pueden validar.");
        }

        // One-vote-per-user-per-target dedup (prevents quorum / fund-transfer bypass)
        if (targetVoteRepo.existsByUserIdAndTargetTypeAndTargetId(userId, TargetVote.VoteTarget.MILESTONE,
                milestoneId)) {
            throw new RuntimeException("Ya has emitido tu voto de validaciÃ³n para este hito.");
        }

        // Vote logic
        if (positive)
            m.setPositiveVotes(m.getPositiveVotes() + 1);
        else
            m.setNegativeVotes(m.getNegativeVotes() + 1);
        milestoneRepo.save(m);

        TargetVote tv = TargetVote.builder()
                .userId(userId)
                .targetType(TargetVote.VoteTarget.MILESTONE)
                .targetId(milestoneId)
                .positive(positive)
                .timestamp(System.currentTimeMillis())
                .build();
        targetVoteRepo.save(tv);

        // Validation Quorum: let's say 10% of locality population or a fixed number for
        // demo
        long totalCitizens = findLocality(project.getZone())
                .map(d -> (long) d.getTotalPopulation())
                .orElse(100L); // Fallback

        long validationTarget = calculateValidationVotes(totalCitizens);
        if (positive && m.getPositiveVotes() >= validationTarget) {
            return executeMilestonePayment(m, project);
        }

        return "Voto de validaciÃ³n registrado.";
    }

    private String executeMilestonePayment(ProposalMilestone m, PublicWorkProject project) {
        m.setStatus(ProposalMilestone.MilestoneStatus.VALIDATED);
        milestoneRepo.save(m);

        User company = userRepo.findById(project.getExecutorCompanyId()).orElseThrow();
        company.setWalletBalance(company.getWalletBalance().add(m.getAmount()));
        userRepo.save(company);

        // Advance to next milestone
        BudgetProposal prop = m.getProposal();
        List<ProposalMilestone> all = prop.getMilestones();
        int currentIndex = all.indexOf(m);

        if (currentIndex < all.size() - 1) {
            ProposalMilestone next = all.get(currentIndex + 1);
            next.setStatus(ProposalMilestone.MilestoneStatus.IN_PROGRESS);
            milestoneRepo.save(next);
            project.setCurrentMilestoneIndex(currentIndex + 1);
            project.setBudgetRequired(next.getAmount()); // Next funding goal
            projectRepo.save(project);
            return "Â¡Hito validado y pagado! El proyecto avanza al siguiente hito.";
        } else {
            project.setStatus(PublicWorkProject.ProjectStatus.COMPLETED);
            projectRepo.save(project);
            return "Â¡Hito final validado! Proyecto completado satisfactoriamente.";
        }
    }

    // --- SMART CONTRACT EXECUTION PHASES ---

    public String markWorkFinished(Long projectId, Long companyId) {
        PublicWorkProject project = projectRepo.findById(projectId).orElseThrow();
        if (!project.getExecutorCompanyId().equals(companyId))
            throw new RuntimeException("No eres la empresa ejecutora.");
        if (project.getStatus() != PublicWorkProject.ProjectStatus.IN_PROGRESS)
            throw new RuntimeException("El proyecto no estÃ¡ en progreso.");

        project.setStatus(PublicWorkProject.ProjectStatus.VALIDATION_PHASE);
        projectRepo.save(project);
        return "Obra marcada como terminada. Inicia fase de certificaciÃ³n ciudadana.";
    }

    @Transactional
    public String voteValidation(Long userId, Long projectId, boolean isPositive) {
        User user = userRepo.findById(userId).orElseThrow();
        if (user.getRole() == User.UserRole.COMPANY)
            throw new RuntimeException("Empresas no pueden validar.");

        PublicWorkProject project = projectRepo.findById(projectId).orElseThrow();
        if (project.getStatus() != PublicWorkProject.ProjectStatus.VALIDATION_PHASE)
            throw new RuntimeException("Proyecto no estÃ¡ en fase de validaciÃ³n.");

        if (project.getScope() == PublicWorkProject.ProjectScope.LOCAL
                && !project.getZone().equalsIgnoreCase(user.getLocality())) {
            throw new RuntimeException("Solo residentes pueden validar.");
        }

        if (voteRepo.findByUserIdAndProjectIdAndType(userId, projectId, Vote.VoteType.VALIDATION).isPresent()) {
            throw new RuntimeException("Ya has emitido tu voto de validaciÃ³n.");
        }

        Vote v = new Vote();
        v.setUserId(userId);
        v.setProjectId(projectId);
        v.setType(Vote.VoteType.VALIDATION);
        v.setPositiveValidation(isPositive);
        voteRepo.save(v);

        if (isPositive)
            project.setValidationPositiveVotes(project.getValidationPositiveVotes() + 1);
        else
            project.setValidationNegativeVotes(project.getValidationNegativeVotes() + 1);

        // CHECK SMART CONTRACT CONDITION ( > 50% of the target threshold or population
        // segment)
        long totalCitizens = findLocality(project.getZone())
                .map(d -> (long) d.getTotalPopulation())
                .orElseGet(() -> userRepo.countByLocalityAndRole(project.getZone(), User.UserRole.CITIZEN));

        long validationTarget = calculateValidationVotes(totalCitizens);
        if (totalCitizens > 0 && isPositive) {
            if (project.getValidationPositiveVotes() > validationTarget) {
                return executeSmartContractPayment(project);
            }
        }

        projectRepo.save(project);
        return "Voto de validaciÃ³n registrado.";
    }

    @Transactional
    public BudgetProposal submitProposal(BudgetProposal proposal) {
        User company = userRepo.findById(proposal.getCompanyId())
                .orElseThrow(() -> new RuntimeException("Empresa no encontrada"));
        if (company.getRole() != User.UserRole.COMPANY)
            throw new RuntimeException("Solo las empresas pueden subir propuestas de presupuesto.");

        PublicWorkProject project = projectRepo.findById(proposal.getProjectId())
                .orElseThrow(() -> new RuntimeException("Proyecto no encontrado"));
        if (project.getStatus() != PublicWorkProject.ProjectStatus.PROPOSED)
            throw new RuntimeException("El proyecto ya no acepta nuevas propuestas.");

        proposal.setCompanyName(company.getFullName());
        proposal.setVotes(0);

        // Ensure milestones are linked back to bid
        if (proposal.getMilestones() != null) {
            proposal.getMilestones().forEach(m -> m.setProposal(proposal));
        }

        BudgetProposal saved = budgetRepo.save(proposal);

        // Create a SocialPost to notify in the chat
        SocialPost post = SocialPost.builder()
                .projectId(saved.getProjectId())
                .authorId(saved.getCompanyId())
                .authorName(saved.getCompanyName())
                .content(saved.getDescription())
                .timestamp(System.currentTimeMillis())
                .channel("GLOBAL")
                .budgetProposalId(saved.getId())
                .budgetAmount(saved.getAmount().toString())
                .mediaType(SocialPost.MediaType.TEXT)
                .build();
        postRepo.save(post);

        return saved;
    }

    @Transactional
    public BudgetProposal updateProposal(Long id, BudgetProposal updatedProposal, Long requesterId) {
        BudgetProposal existing = budgetRepo.findById(id)
                .orElseThrow(() -> new RuntimeException("Propuesta no encontrada"));

        if (!existing.getCompanyId().equals(requesterId)) {
            throw new OwnershipDeniedException("No tienes permiso para modificar esta propuesta.");
        }

        PublicWorkProject project = projectRepo.findById(existing.getProjectId())
                .orElseThrow(() -> new RuntimeException("Proyecto no encontrado"));

        if (project.getStatus() != PublicWorkProject.ProjectStatus.PROPOSED) {
            throw new RuntimeException("No se puede modificar la propuesta fuera de la fase de licitaciÃ³n.");
        }

        existing.setAmount(updatedProposal.getAmount());
        existing.setDescription(updatedProposal.getDescription());
        existing.setAttachmentUrl(updatedProposal.getAttachmentUrl());

        // Clear and replace milestones to leverage orphanRemoval
        existing.getMilestones().clear();
        if (updatedProposal.getMilestones() != null) {
            updatedProposal.getMilestones().forEach(m -> {
                m.setProposal(existing);
                existing.getMilestones().add(m);
            });
        }

        return budgetRepo.save(existing);
    }

    @Transactional
    public void deleteProposal(Long id, Long requesterId) {
        BudgetProposal existing = budgetRepo.findById(id)
                .orElseThrow(() -> new RuntimeException("Propuesta no encontrada"));

        if (!existing.getCompanyId().equals(requesterId)) {
            throw new OwnershipDeniedException("No tienes permiso para eliminar esta propuesta.");
        }

        PublicWorkProject project = projectRepo.findById(existing.getProjectId())
                .orElseThrow(() -> new RuntimeException("Proyecto no encontrado"));

        if (project.getStatus() != PublicWorkProject.ProjectStatus.PROPOSED) {
            throw new RuntimeException("No se puede eliminar la propuesta fuera de la fase de licitaciÃ³n.");
        }

        budgetRepo.delete(existing);
    }

    private String executeSmartContractPayment(PublicWorkProject project) {
        User company = userRepo.findById(project.getExecutorCompanyId()).orElseThrow();
        // Transfer funds (Conceptually, assumes funds are in system escrow)
        company.setWalletBalance(company.getWalletBalance().add(project.getBudgetRequired()));
        userRepo.save(company);

        project.setStatus(PublicWorkProject.ProjectStatus.COMPLETED);
        projectRepo.save(project);

        return "Â¡CERTIFICACIÃ“N EXITOSA! Smart Contract ejecutado: Fondos transferidos a " + company.getFullName();
    }

    public boolean isSponsor(Long userId, Long projectId) {
        return voteRepo.findByUserIdAndProjectIdAndType(userId, projectId, Vote.VoteType.SPONSORSHIP).isPresent();
    }

    @Transactional
    public String voteToCloseProject(Long userId, Long projectId) {
        if (!isSponsor(userId, projectId)) {
            throw new RuntimeException("Solo los patrocinadores pueden votar para cerrar el proyecto.");
        }

        Vote v = new Vote();
        v.setUserId(userId);
        v.setProjectId(projectId);
        v.setType(Vote.VoteType.CLOSE_REQUEST); // Need to add this to Enum

        Optional<Vote> existing = voteRepo.findByUserIdAndProjectIdAndType(userId, projectId,
                Vote.VoteType.CLOSE_REQUEST);
        if (existing.isPresent())
            return "Ya has votado para cerrar.";

        voteRepo.save(v);

        long closeVotes = voteRepo.countByProjectIdAndType(projectId, Vote.VoteType.CLOSE_REQUEST);
        // Requirement: "Several sponsors", let's say > 2 (i.e., 3 votes)
        if (closeVotes >= 3) {
            PublicWorkProject p = projectRepo.findById(projectId).orElseThrow();
            p.setStatus(PublicWorkProject.ProjectStatus.CLOSED);
            ;
            projectRepo.save(p);
            return "El proyecto ha sido CERRADO por votaciÃ³n de los patrocinadores.";
        }

        return "Voto de cierre registrado. (" + closeVotes + "/3)";
    }

    public long getLocalityPopulation(String cityName) {
        if (cityName == null)
            return 0;
        return findLocality(cityName.trim())
                .map(d -> (long) d.getTotalPopulation())
                .orElse(0L);
    }

    public long calculateTargetVotes(long population) {
        if (population <= 0) return 10L;
        if (population <= 2000) return Math.max(5L, (long) (population * 0.05));
        if (population <= 20000) return Math.max(15L, (long) (population * 0.015));
        if (population <= 100000) return Math.max(50L, (long) (population * 0.005));
        if (population <= 500000) return Math.max(100L, (long) (population * 0.002));
        return Math.min(1500L, Math.max(250L, (long) (population * 0.0005)));
    }

    public long calculateValidationVotes(long population) {
        if (population <= 0) return 5L;
        if (population <= 50) return Math.max(2L, (long) (population * 0.10));
        return Math.max(3L, calculateTargetVotes(population) / 2);
    }

    public java.util.List<String> getAllProvinces() {
        return demographicsRepo.findDistinctProvinces();
    }

    public java.util.List<com.civicworks.model.mysql.LocalityDemographics> getLocalitiesByProvince(
            String provinceName) {
        return demographicsRepo.findByProvinceNameOrderByCityNameAsc(provinceName);
    }

    public BudgetProposal getProposalById(Long id) {
        return budgetRepo.findById(id).orElseThrow();
    }

    public java.util.List<BudgetProposal> getProposalsByProjectId(Long projectId) {
        return budgetRepo.findByProjectId(projectId);
    }

    // --- CHANGE REQUEST METHODS ---

    @Transactional
    public ProjectChangeRequest submitChangeRequest(ProjectChangeRequest request, Long companyId) {
        PublicWorkProject project = projectRepo.findById(request.getProjectId()).orElseThrow();
        if (!project.getExecutorCompanyId().equals(companyId)) {
            throw new RuntimeException("No tienes permiso para solicitar cambios en este proyecto.");
        }

        request.setStatus(ProjectChangeRequest.RequestStatus.PENDING);
        request.setCreatedAt(LocalDateTime.now());
        ProjectChangeRequest saved = changeRequestRepo.save(request);

        // Create Chat Notification
        String content = "ðŸ“£ SOLICITUD DE CAMBIO: La empresa propone modificaciones.\n" +
                "Motivo: " + request.getReason() + "\n";

        if (request.getType() == ProjectChangeRequest.ChangeType.BUDGET
                || request.getType() == ProjectChangeRequest.ChangeType.BOTH) {
            content += "ðŸ’° Presupuesto: $" + request.getOriginalBudget() + " âž” $" + request.getProposedBudget() + "\n";
        }
        if (request.getType() == ProjectChangeRequest.ChangeType.TIMELINE
                || request.getType() == ProjectChangeRequest.ChangeType.BOTH) {
            content += "ðŸ“… Fecha: " + request.getOriginalDate() + " âž” " + request.getProposedDate() + "\n";
        }
        content += "Â¡Vecinos, voten para aprobar o rechazar este cambio!";

        SocialPost post = SocialPost.builder()
                .projectId(request.getProjectId())
                .authorId(companyId)
                .authorName("SISTEMA / " + (request.getMilestoneId() != null ? "Hito" : "Proyecto"))
                .content(content)
                .timestamp(System.currentTimeMillis())
                .channel("LOCAL")
                .changeRequestId(saved.getId()) // Ensure SocialPost has this field
                .mediaType(SocialPost.MediaType.TEXT)
                .build();
        postRepo.save(post);

        return saved;
    }

    @Transactional
    public String voteChangeRequest(Long userId, Long requestId, boolean positive) {
        User user = userRepo.findById(userId).orElseThrow();
        ProjectChangeRequest request = changeRequestRepo.findById(requestId).orElseThrow();
        PublicWorkProject project = projectRepo.findById(request.getProjectId()).orElseThrow();

        if (user.getRole() == User.UserRole.COMPANY)
            throw new RuntimeException("Empresas no pueden votar solicitudes de cambio.");

        // Geofencing
        if (project.getScope() == PublicWorkProject.ProjectScope.LOCAL
                && !project.getZone().equalsIgnoreCase(user.getLocality())) {
            throw new RuntimeException("Solo residentes locales pueden votar cambios.");
        }

        // One-vote-per-user-per-target dedup (prevents quorum / fund-transfer bypass)
        if (targetVoteRepo.existsByUserIdAndTargetTypeAndTargetId(userId, TargetVote.VoteTarget.CHANGE_REQUEST,
                requestId)) {
            throw new RuntimeException("Ya has emitido tu voto para esta solicitud de cambio.");
        }

        if (positive)
            request.setPositiveVotes(request.getPositiveVotes() + 1);
        else
            request.setNegativeVotes(request.getNegativeVotes() + 1);

        changeRequestRepo.save(request);

        TargetVote tv = TargetVote.builder()
                .userId(userId)
                .targetType(TargetVote.VoteTarget.CHANGE_REQUEST)
                .targetId(requestId)
                .positive(positive)
                .timestamp(System.currentTimeMillis())
                .build();
        targetVoteRepo.save(tv);

        // Quorum Check: validation target for approval
        long totalCitizens = findLocality(project.getZone())
                .map(d -> (long) d.getTotalPopulation())
                .orElse(100L);

        long changeTarget = calculateValidationVotes(totalCitizens);
        if (positive && request.getPositiveVotes() >= changeTarget) {
            applyChangeRequest(request, project);
            return "Solicitud de cambio APROBADA y aplicada.";
        }

        return "Voto registrado.";
    }

    private void applyChangeRequest(ProjectChangeRequest request, PublicWorkProject project) {
        request.setStatus(ProjectChangeRequest.RequestStatus.APPROVED);
        changeRequestRepo.save(request);

        if (request.getMilestoneId() != null) {
            ProposalMilestone m = milestoneRepo.findById(request.getMilestoneId()).orElseThrow();
            if (request.getProposedBudget() != null)
                m.setAmount(request.getProposedBudget());
            milestoneRepo.save(m);
        } else {
            // Project level changes (budget required, etc)
            if (request.getProposedBudget() != null)
                project.setBudgetRequired(request.getProposedBudget());
            projectRepo.save(project);
        }

        // Notify in chat
        SocialPost post = SocialPost.builder()
                .projectId(project.getId())
                .authorId(0L)
                .authorName("SISTEMA")
                .content("âœ… SOLICITUD DE CAMBIO APROBADA: Los nuevos valores han sido aplicados.")
                .timestamp(System.currentTimeMillis())
                .channel("LOCAL")
                .mediaType(SocialPost.MediaType.TEXT)
                .build();
        postRepo.save(post);
    }
}
