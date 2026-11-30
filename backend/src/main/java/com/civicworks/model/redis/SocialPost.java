package com.civicworks.model.redis;

import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Data;
import lombok.NoArgsConstructor;
import org.springframework.data.annotation.Id;
import org.springframework.data.redis.core.RedisHash;
import org.springframework.data.redis.core.index.Indexed;
import java.util.List;

@RedisHash("SocialPost")
@Data
@NoArgsConstructor
@AllArgsConstructor
@Builder
public class SocialPost {
    @Id
    private String id;
    @Indexed
    private Long projectId;

    private String content;
    private String authorName;

    @Indexed
    private Long authorId;

    private long timestamp;

    @Indexed
    private String channel;

    // Transparency & Threading
    @Indexed
    private Long milestoneId;
    @Indexed
    private String parentPostId;

    // Geolocation Audit
    private Double latitude;
    private Double longitude;

    // Change Request Data
    private Long changeRequestId;

    // Proposal Data
    private Long budgetProposalId;
    private String budgetAmount;

    // Rich Media
    private List<String> imageUrls;
    private String documentUrl;
    private String videoUrl;
    private MediaType mediaType;

    public enum MediaType {
        TEXT, IMAGE, DOCUMENT, AUDIO, VIDEO, GIF
    }
}
