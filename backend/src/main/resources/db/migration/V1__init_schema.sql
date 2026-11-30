CREATE TABLE User (
    id BIGINT PRIMARY KEY,
    username VARCHAR(255) NOT NULL,
    -- other user fields based on JPA entity
);

CREATE TABLE PublicWorkProject (
    id BIGINT PRIMARY KEY,
    name VARCHAR(255) NOT NULL,
    -- other project fields based on JPA entity
);

CREATE TABLE Milestone (
    id BIGINT PRIMARY KEY,
    project_id BIGINT NOT NULL,
    name VARCHAR(255) NOT NULL,
    -- other milestone fields based on JPA entity
    FOREIGN KEY (project_id) REFERENCES PublicWorkProject(id)
);

CREATE TABLE ProposalMilestone (
    id BIGINT PRIMARY KEY,
    milestone_id BIGINT NOT NULL,
    proposal_id BIGINT NOT NULL,
    -- other proposal milestone fields based on JPA entity
    FOREIGN KEY (milestone_id) REFERENCES Milestone(id),
    FOREIGN KEY (proposal_id) REFERENCES BudgetProposal(id)
);

CREATE TABLE BudgetProposal (
    id BIGINT PRIMARY KEY,
    name VARCHAR(255) NOT NULL,
    amount DECIMAL(10, 2) NOT NULL,
    -- other budget proposal fields based on JPA entity
);

CREATE TABLE Transaction (
    id BIGINT PRIMARY KEY,
    description VARCHAR(100),
    amount DECIMAL(10, 2),
    -- other transaction fields based on JPA entity
);

CREATE TABLE Vote (
    id BIGINT PRIMARY KEY,
    transaction_id BIGINT NOT NULL,
    voter_id BIGINT NOT NULL,
    vote_choice VARCHAR(50),
    -- other vote fields based on JPA entity
    FOREIGN KEY (transaction_id) REFERENCES Transaction(id)
);

CREATE TABLE Investment (
    id BIGINT PRIMARY KEY,
    asset_name VARCHAR(255) NOT NULL,
    amount DECIMAL(10, 2) NOT NULL,
    -- other investment fields based on JPA entity
);

CREATE TABLE Employment (
    id BIGINT PRIMARY KEY,
    user_id BIGINT NOT NULL,
    position VARCHAR(255),
    salary DECIMAL(10, 2),
    -- other employment fields based on JPA entity
    FOREIGN KEY (user_id) REFERENCES User(id)
);

CREATE TABLE Skill (
    id BIGINT PRIMARY KEY,
    user_id BIGINT NOT NULL,
    skill_name VARCHAR(255),
    proficiency INT,
    -- other skill fields based on JPA entity
    FOREIGN KEY (user_id) REFERENCES User(id)
);

CREATE TABLE ProjectChangeRequest (
    id BIGINT PRIMARY KEY,
    project_id BIGINT NOT NULL,
    request_details TEXT,
    status VARCHAR(50),
    -- other PCR fields based on JPA entity
    FOREIGN KEY (project_id) REFERENCES PublicWorkProject(id)
);

CREATE TABLE LocalityDemographics (
    id BIGINT PRIMARY KEY,
    locality_name VARCHAR(255) NOT NULL,
    population INT,
    -- other LD fields based on JPA entity
);