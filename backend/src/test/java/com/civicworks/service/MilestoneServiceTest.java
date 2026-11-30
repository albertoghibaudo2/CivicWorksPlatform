package com.civicworks.service;

import com.civicworks.model.mysql.Milestone;
import com.civicworks.model.mysql.PublicWorkProject;
import com.civicworks.model.mysql.User;
import com.civicworks.repository.mysql.MilestoneRepository;
import com.civicworks.repository.mysql.ProjectRepository;
import com.civicworks.repository.mysql.UserRepository;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;
import org.mockito.ArgumentCaptor;
import org.mockito.InjectMocks;
import org.mockito.Mock;
import org.mockito.junit.jupiter.MockitoExtension;

import java.math.BigDecimal;
import java.util.List;
import java.util.Optional;

import static org.junit.jupiter.api.Assertions.*;
import static org.mockito.ArgumentMatchers.any;
import static org.mockito.Mockito.*;

@ExtendWith(MockitoExtension.class)
public class MilestoneServiceTest {

    @Mock
    private MilestoneRepository milestoneRepository;
    @Mock
    private ProjectRepository projectRepository;
    @Mock
    private UserRepository userRepository;

    @InjectMocks
    private MilestoneService milestoneService;

    @Test
    public void testGetMilestonesByProject() {
        Milestone m = Milestone.builder().name("Foundation").percentage(20).build();
        when(milestoneRepository.findByProjectId(1L)).thenReturn(List.of(m));

        List<Milestone> result = milestoneService.getMilestonesByProject(1L);

        assertEquals(1, result.size());
        assertEquals("Foundation", result.get(0).getName());
    }

    @Test
    public void testCreateMilestone_Success() {
        PublicWorkProject project = PublicWorkProject.builder().id(1L).title("Park").build();
        when(projectRepository.findById(1L)).thenReturn(Optional.of(project));
        when(milestoneRepository.save(any(Milestone.class))).thenAnswer(i -> i.getArguments()[0]);

        Milestone input = Milestone.builder()
                .name("Foundation")
                .description("Lay foundation")
                .percentage(20)
                .build();

        Milestone result = milestoneService.createMilestone(1L, input);

        ArgumentCaptor<Milestone> captor = ArgumentCaptor.forClass(Milestone.class);
        verify(milestoneRepository).save(captor.capture());
        Milestone saved = captor.getValue();
        assertEquals(project, saved.getProject());
        assertEquals(Milestone.MilestoneStatus.PENDING, saved.getStatus());
        assertEquals("Foundation", result.getName());
    }

    @Test
    public void testCreateMilestone_ProjectNotFound() {
        when(projectRepository.findById(99L)).thenReturn(Optional.empty());

        assertThrows(RuntimeException.class,
                () -> milestoneService.createMilestone(99L, Milestone.builder().name("X").build()));
    }

    @Test
    public void testCompleteMilestone_ReleasesEscrow() {
        PublicWorkProject project = PublicWorkProject.builder().id(1L).executorCompanyId(7L).build();
        Milestone milestone = Milestone.builder()
                .id(5L)
                .project(project)
                .name("Foundation")
                .allocatedBudget(new BigDecimal("100.00"))
                .status(Milestone.MilestoneStatus.PENDING)
                .build();
        User company = User.builder().id(7L).walletBalance(null).build();

        when(milestoneRepository.findById(5L)).thenReturn(Optional.of(milestone));
        when(userRepository.findById(7L)).thenReturn(Optional.of(company));
        when(milestoneRepository.save(any(Milestone.class))).thenAnswer(i -> i.getArguments()[0]);

        Milestone result = milestoneService.completeMilestone(5L);

        assertEquals(Milestone.MilestoneStatus.COMPLETED, result.getStatus());
        assertNotNull(result.getActualCompletionDate());
        assertEquals(new BigDecimal("100.00"), company.getWalletBalance());
        verify(userRepository).save(company);
    }

    @Test
    public void testCompleteMilestone_NoBudgetNoRelease() {
        PublicWorkProject project = PublicWorkProject.builder().id(1L).executorCompanyId(7L).build();
        Milestone milestone = Milestone.builder()
                .id(5L)
                .project(project)
                .name("Foundation")
                .allocatedBudget(null)
                .status(Milestone.MilestoneStatus.PENDING)
                .build();

        when(milestoneRepository.findById(5L)).thenReturn(Optional.of(milestone));
        when(milestoneRepository.save(any(Milestone.class))).thenAnswer(i -> i.getArguments()[0]);

        Milestone result = milestoneService.completeMilestone(5L);

        assertEquals(Milestone.MilestoneStatus.COMPLETED, result.getStatus());
        verify(userRepository, never()).save(any());
    }

    @Test
    public void testCompleteMilestone_NotFound() {
        when(milestoneRepository.findById(42L)).thenReturn(Optional.empty());

        assertThrows(RuntimeException.class, () -> milestoneService.completeMilestone(42L));
    }
}
