CREATE TABLE target_votes (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    user_id BIGINT NOT NULL,
    target_type VARCHAR(50) NOT NULL,
    target_id BIGINT NOT NULL,
    positive BIT NOT NULL,
    timestamp BIGINT,
    UNIQUE KEY uk_target_vote (user_id, target_type, target_id)
);
