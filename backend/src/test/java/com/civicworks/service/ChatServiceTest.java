package com.civicworks.service;

import com.civicworks.model.mysql.PublicWorkProject;
import com.civicworks.model.mysql.User;
import com.civicworks.model.mysql.Vote;
import com.civicworks.model.redis.SocialPost;
import com.civicworks.repository.mysql.ProjectRepository;
import com.civicworks.repository.mysql.UserRepository;
import com.civicworks.repository.mysql.VoteRepository;
import com.civicworks.repository.redis.SocialPostRepository;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;
import org.mockito.InjectMocks;
import org.mockito.Mock;
import org.mockito.junit.jupiter.MockitoExtension;

import java.util.Arrays;
import java.util.List;
import java.util.Optional;

import static org.junit.jupiter.api.Assertions.*;
import static org.mockito.ArgumentMatchers.any;
import static org.mockito.Mockito.*;

@ExtendWith(MockitoExtension.class)
public class ChatServiceTest {

    @Mock
    private SocialPostRepository postRepo;
    @Mock
    private UserRepository userRepo;
    @Mock
    private ProjectRepository projectRepo;
    @Mock
    private VoteRepository voteRepo;

    @InjectMocks
    private ChatService chatService;

    @Test
    public void testCreatePost_Success() {
        User user = new User();
        user.setId(1L);
        user.setLocality("Rosario");

        PublicWorkProject project = new PublicWorkProject();
        project.setId(10L);
        project.setZone("Rosario");

        SocialPost post = new SocialPost();
        post.setAuthorId(1L);
        post.setProjectId(10L);
        post.setChannel("LOCAL");
        post.setContent("Hello");

        when(userRepo.findById(1L)).thenReturn(Optional.of(user));
        when(projectRepo.findById(10L)).thenReturn(Optional.of(project));
        when(postRepo.save(any(SocialPost.class))).thenAnswer(i -> i.getArguments()[0]);

        SocialPost created = chatService.createPost(post);

        assertNotNull(created.getTimestamp());
        assertEquals("Hello", created.getContent());
    }

    @Test
    public void testCreatePost_WrongZone() {
        User user = new User();
        user.setId(1L);
        user.setLocality("Cordoba"); // Diff zone

        PublicWorkProject project = new PublicWorkProject();
        project.setId(10L);
        project.setZone("Rosario");

        SocialPost post = new SocialPost();
        post.setAuthorId(1L);
        post.setProjectId(10L);
        post.setChannel("LOCAL");

        when(userRepo.findById(1L)).thenReturn(Optional.of(user));
        when(projectRepo.findById(10L)).thenReturn(Optional.of(project));

        assertThrows(RuntimeException.class, () -> chatService.createPost(post));
    }

    @Test
    public void testSearchPosts() {
        SocialPost p1 = new SocialPost();
        p1.setContent("Hello World");
        SocialPost p2 = new SocialPost();
        p2.setContent("Bye World");

        when(postRepo.findByProjectId(10L)).thenReturn(Arrays.asList(p1, p2));

        List<SocialPost> results = chatService.searchPosts(10L, "Hello");

        assertEquals(1, results.size());
        assertEquals("Hello World", results.get(0).getContent());
    }

    @Test
    public void testDeletePost_AsAuthor() {
        SocialPost post = new SocialPost();
        post.setId("post-1");
        post.setProjectId(10L);
        post.setAuthorId(1L);

        when(postRepo.findById("post-1")).thenReturn(Optional.of(post));

        chatService.deletePost("post-1", 1L); // requester is author

        verify(postRepo, times(1)).delete(post);
    }

    @Test
    public void testDeletePost_AsSponsor() {
        SocialPost post = new SocialPost();
        post.setId("post-1");
        post.setProjectId(10L);
        post.setAuthorId(2L); // Author is someone else

        when(postRepo.findById("post-1")).thenReturn(Optional.of(post));
        // Mock sponsor check
        when(voteRepo.findByUserIdAndProjectIdAndType(1L, 10L, Vote.VoteType.SPONSORSHIP))
                .thenReturn(Optional.of(new Vote()));

        chatService.deletePost("post-1", 1L); // requester is sponsor

        verify(postRepo, times(1)).delete(post);
    }
}
