package com.civicworks.controller;

import com.civicworks.model.mysql.Milestone;
import com.civicworks.service.MilestoneService;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;
import io.swagger.v3.oas.annotations.security.SecurityRequirements;

import java.util.List;

@RestController
@RequestMapping("/api/works/{projectId}/milestones")
@SecurityRequirements(value = {})
public class MilestoneController {

    private final MilestoneService milestoneService;

    public MilestoneController(MilestoneService milestoneService) {
        this.milestoneService = milestoneService;
    }

    @GetMapping
    public ResponseEntity<List<Milestone>> getMilestones(@PathVariable Long projectId) {
        return ResponseEntity.ok(milestoneService.getMilestonesByProject(projectId));
    }

    @PostMapping
    public ResponseEntity<Milestone> createMilestone(@PathVariable Long projectId, @RequestBody Milestone milestone) {
        return ResponseEntity.ok(milestoneService.createMilestone(projectId, milestone));
    }

    @PostMapping("/{milestoneId}/complete")
    public ResponseEntity<Milestone> completeMilestone(@PathVariable Long projectId, @PathVariable Long milestoneId) {
        return ResponseEntity.ok(milestoneService.completeMilestone(milestoneId));
    }
}
