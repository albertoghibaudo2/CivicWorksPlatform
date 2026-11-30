package com.civicworks.controller;

import com.civicworks.dto.ProjectDTO;
import com.civicworks.model.mysql.PublicWorkProject;
import com.civicworks.model.mysql.BudgetProposal;
import com.civicworks.model.mysql.ProjectChangeRequest;
import com.civicworks.model.redis.SocialPost;
import com.civicworks.security.CivicUserPrincipal;
import com.civicworks.service.PublicWorkService;
import com.civicworks.service.ChatService;
import jakarta.validation.Valid;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.http.ResponseEntity;
import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.web.bind.annotation.*;
import io.swagger.v3.oas.annotations.security.SecurityRequirements;
import java.util.List;
import java.util.Map;
import java.util.stream.Collectors;

@RestController
@RequestMapping("/api/works")
@SecurityRequirements(value = {})
public class WorkController {
    @Autowired
    private PublicWorkService workService;
    @Autowired
    private ChatService chatService;

        private ProjectDTO toProjectDto(PublicWorkProject p) {
        long pop = workService.getLocalityPopulation(p.getZone());
        long targetVotes = workService.calculateTargetVotes(pop);
        return ProjectDTO.fromEntity(p, pop, targetVotes);
    }

    @PostMapping("/propose")
    public ProjectDTO propose(@AuthenticationPrincipal CivicUserPrincipal principal,
            @Valid @RequestBody ProjectDTO projectDto) {
        // The proposer is always the authenticated principal; never trust a client-supplied id.
        projectDto.setProposerId(principal.getId());
        PublicWorkProject project = projectDto.toEntity();
        if (project.getZone() != null)
            project.setZone(project.getZone().trim());
        return toProjectDto(workService.proposeProject(project));
    }

    @GetMapping
    public List<ProjectDTO> getAll() {
        return workService.getAllProjects().stream()
                .map(this::toProjectDto)
                .collect(Collectors.toList());
    }

    @GetMapping("/{id}/context")
    public ResponseEntity<?> getProjectContext(@PathVariable Long id) {
        PublicWorkProject p = workService.getAllProjects().stream()
                .filter(proj -> proj.getId().equals(id))
                .findFirst().orElseThrow();

        long pop = workService.getLocalityPopulation(p.getZone());
        return ResponseEntity.ok(java.util.Map.of(
                "population", pop,
                "targetVotes", workService.calculateTargetVotes(pop)
        ));
    }

    @GetMapping("/my-proposals")
    public List<ProjectDTO> getMyProposals(@AuthenticationPrincipal CivicUserPrincipal principal) {
        return workService.getProjectsByProposer(principal.getId()).stream()
                .map(this::toProjectDto)
                .collect(Collectors.toList());
    }

    @PostMapping("/vote-proposal")
    public ResponseEntity<?> voteProposal(@AuthenticationPrincipal CivicUserPrincipal principal,
            @RequestParam Long proposalId) {
        String result = workService.voteForBudgetProposal(principal.getId(), proposalId);
        return ResponseEntity.ok(result);
    }

    @GetMapping("/demographics/provinces")
    public List<String> getProvinces() {
        return workService.getAllProvinces();
    }

    @GetMapping("/demographics/localities")
    public List<Map<String, Object>> getLocalities(@RequestParam String province) {
        return workService.getLocalitiesByProvince(province).stream()
                .map(d -> {
                    Map<String, Object> map = new java.util.HashMap<>();
                    map.put("codgl", d.getCodgl());
                    map.put("cityName", d.getCityName());
                    map.put("name", d.getCityName());
                    map.put("population", d.getTotalPopulation());
                    map.put("housingUnits", d.getHousingUnits());
                    return map;
                })
                .collect(Collectors.toList());
    }

    @PostMapping("/{id}/sponsor")
    public ResponseEntity<?> sponsorProject(@AuthenticationPrincipal CivicUserPrincipal principal,
            @PathVariable Long id) {
        return ResponseEntity.ok(workService.sponsorProject(principal.getId(), id));
    }

    @PostMapping("/{id}/close-vote")
    public ResponseEntity<?> voteToCloseProject(@AuthenticationPrincipal CivicUserPrincipal principal,
            @PathVariable Long id) {
        return ResponseEntity.ok(workService.voteToCloseProject(principal.getId(), id));
    }

    @DeleteMapping("/posts/{postId}")
    public void deletePost(@AuthenticationPrincipal CivicUserPrincipal principal, @PathVariable String postId) {
        chatService.deletePost(postId, principal.getId());
    }

    @GetMapping("/proposal/{id}")
    public BudgetProposal getProposal(@PathVariable Long id) {
        return workService.getProposalById(id);
    }

    @GetMapping("/{projectId}/proposals")
    public List<BudgetProposal> getProposalsByProject(@PathVariable Long projectId) {
        return workService.getProposalsByProjectId(projectId);
    }

    @PostMapping("/submit-proposal")
    public BudgetProposal submitProposal(@AuthenticationPrincipal CivicUserPrincipal principal,
            @RequestBody BudgetProposal proposal) {
        // The submitting company is always the authenticated principal.
        proposal.setCompanyId(principal.getId());
        return workService.submitProposal(proposal);
    }

    @PutMapping("/proposal/{id}")
    public BudgetProposal updateProposal(@AuthenticationPrincipal CivicUserPrincipal principal, @PathVariable Long id,
            @RequestBody BudgetProposal proposal) {
        return workService.updateProposal(id, proposal, principal.getId());
    }

    @DeleteMapping("/proposal/{id}")
    public void deleteProposal(@AuthenticationPrincipal CivicUserPrincipal principal, @PathVariable Long id) {
        workService.deleteProposal(id, principal.getId());
    }

    @PostMapping("/{id}/finish")
    public ResponseEntity<?> finishWork(@AuthenticationPrincipal CivicUserPrincipal principal, @PathVariable Long id) {
        return ResponseEntity.ok(workService.markWorkFinished(id, principal.getId()));
    }

    @PostMapping("/{id}/validate")
    public ResponseEntity<?> validateWork(@AuthenticationPrincipal CivicUserPrincipal principal, @PathVariable Long id,
            @RequestParam boolean positive) {
        return ResponseEntity.ok(workService.voteValidation(principal.getId(), id, positive));
    }

    @PostMapping("/{projectId}/posts")
    public SocialPost createPost(@AuthenticationPrincipal CivicUserPrincipal principal, 
                                 @PathVariable Long projectId, 
                                 @RequestBody SocialPost post) {
        if (principal != null) {
            post.setAuthorId(principal.getId());
        }
        post.setProjectId(projectId);
        return chatService.createPost(post);
    }

    @PostMapping("/milestones/{milestoneId}/mark-complete")
    public ResponseEntity<?> markMilestoneComplete(@AuthenticationPrincipal CivicUserPrincipal principal,
            @PathVariable Long milestoneId, @RequestParam String evidenceUrl) {
        return ResponseEntity.ok(workService.markMilestoneComplete(milestoneId, principal.getId(), evidenceUrl));
    }

    @PostMapping("/milestones/{milestoneId}/validate")
    public ResponseEntity<?> validateMilestone(@AuthenticationPrincipal CivicUserPrincipal principal,
            @PathVariable Long milestoneId, @RequestParam boolean positive) {
        return ResponseEntity.ok(workService.voteMilestoneValidation(principal.getId(), milestoneId, positive));
    }

    @GetMapping("/{projectId}/posts")
    public List<SocialPost> getProjectFeed(@PathVariable Long projectId, @RequestParam String channel) {
        return chatService.getPosts(projectId, channel);
    }

    @GetMapping("/search")
    public List<ProjectDTO> search(@RequestParam String query) {
        return workService.searchProjects(query).stream()
                .map(this::toProjectDto)
                .collect(Collectors.toList());
    }

    @GetMapping("/geo-search")
    public List<ProjectDTO> geoSearch(@RequestParam double lat, @RequestParam double lon,
            @RequestParam double radius) {
        return workService.geoSearch(lat, lon, radius).stream()
                .map(this::toProjectDto)
                .collect(Collectors.toList());
    }

    @GetMapping("/{projectId}/posts/search")
    public List<SocialPost> searchPosts(@PathVariable Long projectId, @RequestParam String query) {
        return chatService.searchPosts(projectId, query);
    }

    @PostMapping("/change-request")
    public ProjectChangeRequest submitChangeRequest(@AuthenticationPrincipal CivicUserPrincipal principal,
            @RequestBody ProjectChangeRequest request) {
        return workService.submitChangeRequest(request, principal.getId());
    }

    @PostMapping("/change-request/{requestId}/vote")
    public ResponseEntity<?> voteChangeRequest(@AuthenticationPrincipal CivicUserPrincipal principal,
            @PathVariable Long requestId, @RequestParam boolean positive) {
        return ResponseEntity.ok(workService.voteChangeRequest(principal.getId(), requestId, positive));
    }
}
