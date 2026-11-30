package com.civicworks.service;

import com.civicworks.model.mysql.User;
import com.civicworks.model.mysql.PublicWorkProject;
import com.civicworks.model.mysql.BudgetProposal;
import com.civicworks.model.redis.SocialPost;
import com.civicworks.repository.mysql.ProjectRepository;
import com.civicworks.repository.mysql.UserRepository;
import com.civicworks.repository.mysql.BudgetProposalRepository;
import com.civicworks.exception.OwnershipDeniedException;
import com.civicworks.repository.redis.SocialPostRepository;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import java.util.List;
import java.util.stream.Collectors;
import java.math.BigDecimal;

@Service
public class ChatService {
    @Autowired
    private SocialPostRepository postRepo;
    @Autowired
    private UserRepository userRepo;
    @Autowired
    private ProjectRepository projectRepo;
    @Autowired
    private BudgetProposalRepository budgetRepo;
    @Autowired
    private com.civicworks.repository.mysql.VoteRepository voteRepo;

    public SocialPost createPost(SocialPost post) {
        User user = userRepo.findById(post.getAuthorId())
                .orElseThrow(() -> new RuntimeException("Usuario no encontrado con ID: " + post.getAuthorId()));

        if (post.getAuthorName() == null || post.getAuthorName().isBlank()) {
            post.setAuthorName(user.getFullName());
        }

        if (post.getProjectId() != null) {
            PublicWorkProject project = projectRepo.findById(post.getProjectId())
                    .orElseThrow(() -> new RuntimeException("Proyecto no encontrado con ID: " + post.getProjectId()));

            if ("LOCAL".equalsIgnoreCase(post.getChannel())) {
                String userLoc = user.getLocality();
                String projectZone = project.getZone();
                if (userLoc != null && projectZone != null && !userLoc.trim().isEmpty() && !projectZone.trim().isEmpty()) {
                    boolean matches = userLoc.trim().equalsIgnoreCase(projectZone.trim())
                            || projectZone.toLowerCase().contains(userLoc.toLowerCase())
                            || userLoc.toLowerCase().contains(projectZone.toLowerCase());
                    if (!matches) {
                        throw new RuntimeException("Acceso denegado: No resides en la zona de la obra (" + projectZone + ").");
                    }
                }
            }

            // If it's flagged as a formal proposal (amount present)
            if (post.getBudgetAmount() != null) {
                if (user.getRole() != User.UserRole.COMPANY) {
                    throw new RuntimeException("Solo empresas pueden proponer presupuestos.");
                }
                BudgetProposal bp = new BudgetProposal();
                bp.setProjectId(project.getId());
                bp.setCompanyId(user.getId());
                bp.setCompanyName(user.getFullName());
                bp.setAmount(new BigDecimal(post.getBudgetAmount()));
                // Description can now be the post content (with PDF link usually)
                bp.setDescription(post.getContent());
                bp.setVotes(0);
                bp = budgetRepo.save(bp);

                post.setBudgetProposalId(bp.getId());
            }
        }

        post.setTimestamp(System.currentTimeMillis());
        return postRepo.save(post);
    }

    public List<SocialPost> getPosts(Long projectId, String channel) {
        List<SocialPost> all = postRepo.findByProjectId(projectId);
        return all.stream()
                .filter(p -> p.getChannel() == null 
                        || p.getChannel().equalsIgnoreCase(channel) 
                        || "GLOBAL".equalsIgnoreCase(p.getChannel()))
                .collect(Collectors.toList());
    }

    public List<SocialPost> searchPosts(Long projectId, String query) {
        List<SocialPost> all = postRepo.findByProjectId(projectId);
        String q = query.toLowerCase();
        return all.stream()
                .filter(p -> p.getContent() != null && p.getContent().toLowerCase().contains(q))
                .collect(Collectors.toList());
    }

    public void deletePost(String postId, Long requesterId) {
        SocialPost post = postRepo.findById(postId).orElseThrow(() -> new RuntimeException("Mensaje no encontrado"));

        boolean isAuthor = post.getAuthorId().equals(requesterId);
        boolean isSponsor = voteRepo.findByUserIdAndProjectIdAndType(requesterId, post.getProjectId(),
                com.civicworks.model.mysql.Vote.VoteType.SPONSORSHIP).isPresent();

        if (!isAuthor && !isSponsor) {
            throw new OwnershipDeniedException("No tienes permiso para eliminar este mensaje.");
        }

        postRepo.delete(post);
    }
}
