package com.civicworks.controller;

import com.civicworks.model.mysql.Employment;
import com.civicworks.model.mysql.Skill;
import com.civicworks.model.mysql.User;
import com.civicworks.model.redis.SocialPost;
import com.civicworks.exception.OwnershipDeniedException;
import com.civicworks.security.CivicUserPrincipal;
import com.civicworks.service.ProfileService;
import com.civicworks.service.ChatService;
import jakarta.validation.Valid;
import org.springframework.http.ResponseEntity;
import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.web.bind.annotation.*;
import io.swagger.v3.oas.annotations.security.SecurityRequirements;

import java.util.List;

@RestController
@RequestMapping("/api/profile")
@SecurityRequirements(value = {})
public class ProfileController {

    private final ProfileService profileService;
    private final ChatService chatService;

    public ProfileController(ProfileService profileService, ChatService chatService) {
        this.profileService = profileService;
        this.chatService = chatService;
    }

    @GetMapping
    public ResponseEntity<User> getProfile(@AuthenticationPrincipal CivicUserPrincipal principal) {
        return ResponseEntity.ok(profileService.getProfile(principal.getId()));
    }

    @GetMapping("/{userId}")
    public ResponseEntity<User> getProfileById(@PathVariable Long userId) {
        return ResponseEntity.ok(profileService.getProfile(userId));
    }

    @PutMapping("/edit")
    public ResponseEntity<User> editProfile(@AuthenticationPrincipal CivicUserPrincipal principal,
            @RequestBody User updatedData) {
        return ResponseEntity.ok(profileService.updateProfile(principal.getId(), updatedData));
    }

    @PutMapping("/{userId}/edit")
    public ResponseEntity<User> editProfileById(@AuthenticationPrincipal CivicUserPrincipal principal,
            @PathVariable Long userId,
            @RequestBody User updatedData) {
        if (principal != null && !principal.getId().equals(userId)) {
            throw new OwnershipDeniedException("No puedes modificar el perfil de otro usuario.");
        }
        return ResponseEntity.ok(profileService.updateProfile(userId, updatedData));
    }

    @GetMapping("/wall")
    public ResponseEntity<List<SocialPost>> getWall(@AuthenticationPrincipal CivicUserPrincipal principal) {
        return ResponseEntity.ok(profileService.getWall(principal.getId()));
    }

    @GetMapping("/{userId}/wall")
    public ResponseEntity<List<SocialPost>> getWallByUserId(@PathVariable Long userId) {
        return ResponseEntity.ok(profileService.getWall(userId));
    }

    @PostMapping("/wall/post")
    public ResponseEntity<SocialPost> createWallPost(@AuthenticationPrincipal CivicUserPrincipal principal,
            @RequestBody SocialPost post) {
        post.setAuthorId(principal.getId());
        post.setProjectId(null); // Force it to be a wall post
        return ResponseEntity.ok(chatService.createPost(post));
    }

    @PostMapping("/{userId}/wall/post")
    public ResponseEntity<SocialPost> createWallPostForUser(@AuthenticationPrincipal CivicUserPrincipal principal,
            @PathVariable Long userId,
            @RequestBody SocialPost post) {
        post.setAuthorId(principal != null ? principal.getId() : userId);
        post.setProjectId(null);
        return ResponseEntity.ok(chatService.createPost(post));
    }

    @PostMapping("/employment/request")
    public ResponseEntity<Employment> requestEmployment(@AuthenticationPrincipal CivicUserPrincipal principal,
            @RequestParam Long employerId, @RequestParam String role) {
        return ResponseEntity.ok(profileService.requestEmployment(principal.getId(), employerId, role));
    }

    @PutMapping("/employment/{id}/validate")
    public ResponseEntity<Employment> validateEmployment(@AuthenticationPrincipal CivicUserPrincipal principal,
            @PathVariable Long id) {
        return ResponseEntity.ok(profileService.validateEmployment(id, principal.getId()));
    }

    @PostMapping("/{userId}/skills")
    public ResponseEntity<List<Skill>> addSkill(@AuthenticationPrincipal CivicUserPrincipal principal,
            @PathVariable Long userId, @RequestParam String skillName, @RequestParam String category) {
        if (!principal.getId().equals(userId)) {
            throw new OwnershipDeniedException("No puedes modificar el perfil de otro usuario.");
        }
        return ResponseEntity.ok(profileService.addSkill(principal.getId(), skillName, category));
    }
}
