package com.civicworks.service;

import com.civicworks.model.mysql.BudgetProposal;
import com.civicworks.model.mysql.LocalityDemographics;
import com.civicworks.model.mysql.ProjectChangeRequest;
import com.civicworks.model.mysql.ProposalMilestone;
import com.civicworks.model.mysql.PublicWorkProject;
import com.civicworks.model.mysql.User;
import com.civicworks.model.mysql.Vote;
import com.civicworks.model.redis.SocialPost;
import com.civicworks.repository.mysql.BudgetProposalRepository;
import com.civicworks.repository.mysql.LocalityDemographicsRepository;
import com.civicworks.repository.mysql.ProjectChangeRequestRepository;
import com.civicworks.repository.mysql.ProjectRepository;
import com.civicworks.repository.mysql.ProposalMilestoneRepository;
import com.civicworks.repository.mysql.UserRepository;
import com.civicworks.repository.mysql.VoteRepository;
import com.civicworks.repository.redis.SocialPostRepository;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;
import org.mockito.InjectMocks;
import org.mockito.Mock;
import org.mockito.junit.jupiter.MockitoExtension;
import org.springframework.data.elasticsearch.core.ElasticsearchOperations;

import java.math.BigDecimal;
import java.util.Optional;

import static org.junit.jupiter.api.Assertions.*;
import static org.mockito.ArgumentMatchers.any;
import static org.mockito.Mockito.*;

@ExtendWith(MockitoExtension.class)
public class PublicWorkServiceTest {

    @Mock
    private ProjectRepository projectRepo;
    @Mock
    private UserRepository userRepo;
    @Mock
    private VoteRepository voteRepo;
    @Mock
    private BudgetProposalRepository budgetRepo;
    @Mock
    private NotificationService notifService;
    @Mock
    private SocialPostRepository postRepo;
    @Mock
    private ProjectEventProducer eventProducer;
    @Mock
    private ElasticsearchOperations esOps;
    @Mock
    private LocalityDemographicsRepository demographicsRepo;
    @Mock
    private ProposalMilestoneRepository milestoneRepo;
    @Mock
    private ProjectChangeRequestRepository changeRequestRepo;

    @Mock
    private com.civicworks.repository.mysql.TargetVoteRepository targetVoteRepo;

    @InjectMocks
    private PublicWorkService publicWorkService;

    @Test
    public void testProposeProject() {
        PublicWorkProject project = new PublicWorkProject();
        project.setTitle("New Park");

        when(projectRepo.save(any(PublicWorkProject.class))).thenAnswer(i -> i.getArguments()[0]);

        PublicWorkProject created = publicWorkService.proposeProject(project);

        assertEquals(PublicWorkProject.ProjectStatus.PROPOSED, created.getStatus());
        assertEquals(1, created.getSponsorsCount());
        assertEquals(BigDecimal.ZERO, created.getBudgetCollected());
        assertNotNull(created.getCreatedAt());
    }

    @Test
    public void testSponsorProject_Success() {
        Long userId = 1L;
        Long projectId = 10L;
        PublicWorkProject project = new PublicWorkProject();
        project.setId(projectId);
        project.setStatus(PublicWorkProject.ProjectStatus.PROPOSED);
        project.setSponsorsCount(1);

        when(projectRepo.findById(projectId)).thenReturn(Optional.of(project));
        when(voteRepo.findByUserIdAndProjectIdAndType(userId, projectId, Vote.VoteType.SPONSORSHIP))
                .thenReturn(Optional.empty());

        String result = publicWorkService.sponsorProject(userId, projectId);

        assertTrue(result.contains("Patrocinio registrado"));
        assertEquals(2, project.getSponsorsCount());
        verify(voteRepo, times(1)).save(any(Vote.class));
    }

    @Test
    public void testVoteForBudgetProposal_Success() {
        Long userId = 1L;
        Long proposalId = 100L;

        User user = new User();
        user.setId(userId);
        user.setRole(User.UserRole.CITIZEN);
        user.setLocality("Rosario");

        PublicWorkProject project = new PublicWorkProject();
        project.setId(10L);
        project.setStatus(PublicWorkProject.ProjectStatus.PROPOSED);
        project.setZone("Rosario");
        project.setApprovalVotes(0);

        BudgetProposal proposal = new BudgetProposal();
        proposal.setId(proposalId);
        proposal.setProjectId(10L);
        proposal.setVotes(0);

        when(userRepo.findById(userId)).thenReturn(Optional.of(user));
        when(budgetRepo.findById(proposalId)).thenReturn(Optional.of(proposal));
        when(projectRepo.findById(10L)).thenReturn(Optional.of(project));
        when(voteRepo.findByUserIdAndProjectIdAndType(userId, 10L, Vote.VoteType.PROPOSAL))
                .thenReturn(Optional.empty());
        when(userRepo.countByLocalityAndRole("Rosario", User.UserRole.CITIZEN)).thenReturn(1000L);

        String result = publicWorkService.voteForBudgetProposal(userId, proposalId);

        assertTrue(result.contains("Voto registrado"));
        assertEquals(1, proposal.getVotes());
        assertEquals(1, project.getApprovalVotes());
        verify(voteRepo).save(any(Vote.class));
    }

    @Test
    public void testVoteValidation_Positive() {
        Long userId = 1L;
        Long projectId = 10L;

        User user = new User();
        user.setId(userId);
        user.setRole(User.UserRole.CITIZEN);
        user.setLocality("Rosario");

        PublicWorkProject project = new PublicWorkProject();
        project.setId(projectId);
        project.setStatus(PublicWorkProject.ProjectStatus.VALIDATION_PHASE);
        project.setZone("Rosario");
        project.setValidationPositiveVotes(0);

        when(userRepo.findById(userId)).thenReturn(Optional.of(user));
        when(projectRepo.findById(projectId)).thenReturn(Optional.of(project));
        when(voteRepo.findByUserIdAndProjectIdAndType(userId, projectId, Vote.VoteType.VALIDATION))
                .thenReturn(Optional.empty());
        when(userRepo.countByLocalityAndRole("Rosario", User.UserRole.CITIZEN)).thenReturn(100L);

        String result = publicWorkService.voteValidation(userId, projectId, true);

        assertEquals("Voto de validaciÃ³n registrado.", result);
        assertEquals(1, project.getValidationPositiveVotes());
        verify(voteRepo).save(any(Vote.class));
    }

    @Test
    public void testVoteToCloseProject_Success() {
        Long userId = 1L;
        Long projectId = 10L;

        PublicWorkProject project = new PublicWorkProject();
        project.setId(projectId);
        project.setStatus(PublicWorkProject.ProjectStatus.PROPOSED);

        when(voteRepo.findByUserIdAndProjectIdAndType(userId, projectId, Vote.VoteType.SPONSORSHIP))
                .thenReturn(Optional.of(new Vote()));
        when(voteRepo.findByUserIdAndProjectIdAndType(userId, projectId, Vote.VoteType.CLOSE_REQUEST))
                .thenReturn(Optional.empty());
        when(voteRepo.countByProjectIdAndType(projectId, Vote.VoteType.CLOSE_REQUEST)).thenReturn(3L);
        when(projectRepo.findById(projectId)).thenReturn(Optional.of(project));

        String result = publicWorkService.voteToCloseProject(userId, projectId);

        assertTrue(result.contains("CERRADO"));
        assertEquals(PublicWorkProject.ProjectStatus.CLOSED, project.getStatus());
    }

    @Test
    public void testMarkWorkFinished_Success() {
        Long projectId = 10L;
        Long companyId = 5L;

        PublicWorkProject project = new PublicWorkProject();
        project.setId(projectId);
        project.setExecutorCompanyId(companyId);
        project.setStatus(PublicWorkProject.ProjectStatus.IN_PROGRESS);

        when(projectRepo.findById(projectId)).thenReturn(Optional.of(project));

        String result = publicWorkService.markWorkFinished(projectId, companyId);

        assertTrue(result.contains("terminada"));
        assertEquals(PublicWorkProject.ProjectStatus.VALIDATION_PHASE, project.getStatus());
    }

    @Test
    public void testMarkWorkFinished_Fail_NotExecutor() {
        Long projectId = 10L;
        Long companyId = 5L;

        PublicWorkProject project = new PublicWorkProject();
        project.setId(projectId);
        project.setExecutorCompanyId(6L); // Different company

        when(projectRepo.findById(projectId)).thenReturn(Optional.of(project));

        assertThrows(RuntimeException.class, () -> publicWorkService.markWorkFinished(projectId, companyId));
    }

    @Test
    public void testExecuteSmartContractPayment_Triggered() {
        Long userId = 1L;
        Long projectId = 10L;
        Long companyId = 5L;

        User citizen = new User();
        citizen.setLocality("Rosario");
        citizen.setRole(User.UserRole.CITIZEN);

        User company = new User();
        company.setId(companyId);
        company.setWalletBalance(BigDecimal.ZERO);
        company.setFullName("Acme Corp");

        PublicWorkProject project = new PublicWorkProject();
        project.setId(projectId);
        project.setZone("Rosario");
        project.setStatus(PublicWorkProject.ProjectStatus.VALIDATION_PHASE);
        project.setExecutorCompanyId(companyId);
        project.setBudgetRequired(new BigDecimal("1000.00"));
        project.setValidationPositiveVotes(10); // Current votes

        when(userRepo.findById(userId)).thenReturn(Optional.of(citizen));
        when(projectRepo.findById(projectId)).thenReturn(Optional.of(project));
        when(userRepo.countByLocalityAndRole("Rosario", User.UserRole.CITIZEN)).thenReturn(20L); // Need > 10
        when(userRepo.findById(companyId)).thenReturn(Optional.of(company));
        when(voteRepo.findByUserIdAndProjectIdAndType(userId, projectId, Vote.VoteType.VALIDATION))
                .thenReturn(Optional.empty());

        // We need 11 positive votes to trigger. Current is 10. Our vote adds 1.
        String result = publicWorkService.voteValidation(userId, projectId, true);

        assertTrue(result.contains("EXITOSA"));
        assertEquals(PublicWorkProject.ProjectStatus.COMPLETED, project.getStatus());
        assertEquals(new BigDecimal("1000.00"), company.getWalletBalance());
    }

    @Test
    void voteMilestoneValidation_rejectsDuplicateVote() {
        Long userId = 1L;
        Long milestoneId = 5L;

        User citizen = new User();
        citizen.setId(userId);
        citizen.setRole(User.UserRole.CITIZEN);
        citizen.setLocality("Rosario");

        PublicWorkProject project = new PublicWorkProject();
        project.setId(100L);
        project.setScope(PublicWorkProject.ProjectScope.LOCAL);
        project.setZone("Rosario");

        BudgetProposal proposal = new BudgetProposal();
        proposal.setProjectId(100L);
        ProposalMilestone milestone = ProposalMilestone.builder().proposal(proposal).build();

        when(userRepo.findById(userId)).thenReturn(Optional.of(citizen));
        when(milestoneRepo.findById(milestoneId)).thenReturn(Optional.of(milestone));
        when(projectRepo.findById(100L)).thenReturn(Optional.of(project));
        when(targetVoteRepo.existsByUserIdAndTargetTypeAndTargetId(userId,
                com.civicworks.model.mysql.TargetVote.VoteTarget.MILESTONE, milestoneId))
                .thenReturn(false);

        publicWorkService.voteMilestoneValidation(userId, milestoneId, true);

        // Second attempt must be rejected (one-vote-per-user-per-target).
        when(targetVoteRepo.existsByUserIdAndTargetTypeAndTargetId(userId,
                com.civicworks.model.mysql.TargetVote.VoteTarget.MILESTONE, milestoneId))
                .thenReturn(true);

        RuntimeException ex = assertThrows(RuntimeException.class,
                () -> publicWorkService.voteMilestoneValidation(userId, milestoneId, true));
        assertTrue(ex.getMessage().contains("has emitido"));

        // Exactly one persisted vote record.
        verify(targetVoteRepo, times(1)).save(any(com.civicworks.model.mysql.TargetVote.class));
    }

    @Test
    void voteChangeRequest_rejectsDuplicateVote() {
        Long userId = 1L;
        Long requestId = 7L;

        User citizen = new User();
        citizen.setId(userId);
        citizen.setRole(User.UserRole.CITIZEN);
        citizen.setLocality("Rosario");

        PublicWorkProject project = new PublicWorkProject();
        project.setId(100L);
        project.setScope(PublicWorkProject.ProjectScope.LOCAL);
        project.setZone("Rosario");

        ProjectChangeRequest request = new ProjectChangeRequest();
        request.setProjectId(100L);

        when(userRepo.findById(userId)).thenReturn(Optional.of(citizen));
        when(changeRequestRepo.findById(requestId)).thenReturn(Optional.of(request));
        when(projectRepo.findById(100L)).thenReturn(Optional.of(project));
        when(targetVoteRepo.existsByUserIdAndTargetTypeAndTargetId(userId,
                com.civicworks.model.mysql.TargetVote.VoteTarget.CHANGE_REQUEST, requestId))
                .thenReturn(false);

        publicWorkService.voteChangeRequest(userId, requestId, true);

        when(targetVoteRepo.existsByUserIdAndTargetTypeAndTargetId(userId,
                com.civicworks.model.mysql.TargetVote.VoteTarget.CHANGE_REQUEST, requestId))
                .thenReturn(true);

        RuntimeException ex = assertThrows(RuntimeException.class,
                () -> publicWorkService.voteChangeRequest(userId, requestId, true));
        assertTrue(ex.getMessage().contains("has emitido"));

        verify(targetVoteRepo, times(1)).save(any(com.civicworks.model.mysql.TargetVote.class));
    }
}
