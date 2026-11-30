-- =============================================================================
-- V6: Indexes, Constraints, Audit Fields, and Performance Improvements
-- CivicWorksPlatform - MySQL 8.0
-- =============================================================================

-- -----------------------------------------------------------------------------
-- 1. INDEXES FOR FREQUENTLY QUERIED FIELDS
--    Based on repository derived query methods and native queries
-- -----------------------------------------------------------------------------

-- USERS TABLE
-- UserRepository.findByEmail: exact match (covered by UNIQUE, but explicit for clarity)
-- UserRepository.findByEmailContaining: LIKE '%term%' on email
CREATE INDEX idx_users_email ON users (email);
-- UserRepository.countByLocalityAndRole: composite count query
CREATE INDEX idx_users_locality_role ON users (locality, role);
-- UserRepository.findByVerificationToken: exact match on token
CREATE INDEX idx_users_verification_token ON users (verification_token);
-- Users queried by country/province for locality-based filtering
CREATE INDEX idx_users_country_province ON users (country, province);

-- VOTES TABLE
-- VoteRepository.existsByUserIdAndProjectId: boolean check
-- VoteRepository.findByUserIdAndProjectIdAndType: finder by composite
CREATE INDEX idx_votes_user_project ON votes (userId, projectId);
-- VoteRepository.countByProjectIdAndType: count by project + type
CREATE INDEX idx_votes_project_type ON votes (projectId, type);
-- Additional index for type-based filtering
CREATE INDEX idx_votes_type ON votes (type);

-- TRANSACTIONS TABLE
-- TransactionRepository.findByUserId: all transactions for a user
CREATE INDEX idx_transactions_user ON transactions (userId);
-- TransactionRepository.findByProjectId: all transactions for a project
CREATE INDEX idx_transactions_project ON transactions (projectId);
-- TransactionRepository.findByPreferenceId: exact match
CREATE INDEX idx_transactions_preference ON transactions (preferenceId);
-- TransactionRepository.findByExternalReference: exact match
CREATE INDEX idx_transactions_external_ref ON transactions (externalReference);
-- Transaction status filtering for payment workflows
CREATE INDEX idx_transactions_status ON transactions (status);

-- BUDGET PROPOSALS TABLE
-- BudgetProposalRepository.findByProjectIdAndCompanyId: composite finder
CREATE INDEX idx_budget_proposals_project_company ON budget_proposals (projectId, companyId);
-- BudgetProposal has votes counter, useful for sorting
CREATE INDEX idx_budget_proposals_votes ON budget_proposals (votes);

-- PROPOSAL MILESTONES TABLE
-- FK to budget_proposals for cascade queries
CREATE INDEX idx_proposal_milestones_proposal ON proposal_milestones (proposal_id);
-- Status filtering for milestone progress tracking
CREATE INDEX idx_proposal_milestones_status ON proposal_milestones (status);

-- MILESTONES TABLE
-- MilestoneRepository.findByProjectId: all milestones for a project
CREATE INDEX idx_milestones_project ON milestones (project_id);
-- Status filtering for milestone progress tracking
CREATE INDEX idx_milestones_status ON milestones (status);
-- Date-based queries for completion tracking
CREATE INDEX idx_milestones_estimated_date ON milestones (estimatedCompletionDate);

-- PROJECT CHANGE REQUESTS TABLE
-- ProjectChangeRequestRepository.findByProjectId: all PCR for a project
CREATE INDEX idx_project_change_requests_project ON project_change_requests (projectId);
-- ProjectChangeRequestRepository.findByProjectIdAndStatus: composite finder
CREATE INDEX idx_project_change_requests_project_status ON project_change_requests (projectId, status);

-- INVESTMENTS TABLE
-- InvestmentRepository.findByProjectId: all investments for a project
CREATE INDEX idx_investments_project ON investments (project_id);
-- InvestmentRepository.findByProjectIdAndRefundedFalse: non-refunded investments
CREATE INDEX idx_investments_project_refunded ON investments (project_id, refunded);

-- EMPLOYMENTS TABLE
-- EmploymentRepository.findByEmployeeId: all employments as employee
CREATE INDEX idx_employments_employee ON employments (employee_id);
-- EmploymentRepository.findByEmployerId: all employments as employer
CREATE INDEX idx_employments_employer ON employments (employer_id);
-- Date range queries for employment history
CREATE INDEX idx_employments_dates ON employments (startDate, endDate);

-- USER SKILLS JOIN TABLE
-- ManyToMany join queries
CREATE INDEX idx_user_skills_user ON user_skills (user_id);
CREATE INDEX idx_user_skills_skill ON user_skills (skill_id);

-- PROJECTS TABLE (additional indexes beyond JPA annotations)
-- Spatial query support: findIdsWithin uses lat/lon
CREATE INDEX idx_projects_lat_lon ON projects (latitude, longitude);
-- Title search support
CREATE INDEX idx_projects_title ON projects (title);
-- Expiration date queries for deadline management
CREATE INDEX idx_projects_expiration ON projects (expirationDate);

-- TARGET VOTES TABLE (already has UNIQUE constraint, add covering index)
CREATE INDEX idx_target_votes_user_type ON target_votes (userId, targetType);

-- -----------------------------------------------------------------------------
-- 2. FULL-TEXT INDEXES FOR SEARCH FUNCTIONALITY
--    Supports MATCH ... AGAINST queries for text search
-- -----------------------------------------------------------------------------

-- Projects: title + description search (already has locality fulltext from V4)
CREATE FULLTEXT INDEX idx_projects_fulltext ON projects (title, description);

-- Users: full-text search on name + bio
CREATE FULLTEXT INDEX idx_users_fulltext ON users (fullName, bio);

-- Budget proposals: description search
CREATE FULLTEXT INDEX idx_budget_proposals_fulltext ON budget_proposals (description);

-- Project change requests: reason field search
CREATE FULLTEXT INDEX idx_pcr_fulltext ON project_change_requests (reason);

-- -----------------------------------------------------------------------------
-- 3. DATA INTEGRITY CONSTRAINTS
--    CHECK, UNIQUE, NOT NULL constraints for business rules
-- -----------------------------------------------------------------------------

-- PROJECTS: budget must be non-negative
ALTER TABLE projects ADD CONSTRAINT chk_projects_budget_required CHECK (budgetRequired >= 0);
ALTER TABLE projects ADD CONSTRAINT chk_projects_budget_collected CHECK (budgetCollected >= 0);
ALTER TABLE projects ADD CONSTRAINT chk_projects_approval_votes CHECK (approvalVotes >= 0);
ALTER TABLE projects ADD CONSTRAINT chk_projects_sponsors CHECK (sponsorsCount >= 0);
ALTER TABLE projects ADD CONSTRAINT chk_projects_validation_pos CHECK (validationPositiveVotes >= 0);
ALTER TABLE projects ADD CONSTRAINT chk_projects_validation_neg CHECK (validationNegativeVotes >= 0);

-- BUDGET PROPOSALS: amount must be positive
ALTER TABLE budget_proposals ADD CONSTRAINT chk_budget_proposals_amount CHECK (amount > 0);
ALTER TABLE budget_proposals ADD CONSTRAINT chk_budget_proposals_votes CHECK (votes >= 0);

-- MILESTONES: percentage must be 0-100, budget non-negative
ALTER TABLE milestones ADD CONSTRAINT chk_milestones_percentage CHECK (percentage >= 0 AND percentage <= 100);
ALTER TABLE milestones ADD CONSTRAINT chk_milestones_allocated_budget CHECK (allocatedBudget >= 0);

-- PROPOSAL MILESTONES: amount must be positive, duration positive
ALTER TABLE proposal_milestones ADD CONSTRAINT chk_proposal_milestones_amount CHECK (amount > 0);
ALTER TABLE proposal_milestones ADD CONSTRAINT chk_proposal_milestones_duration CHECK (durationDays > 0);
ALTER TABLE proposal_milestones ADD CONSTRAINT chk_proposal_milestones_pos_votes CHECK (positiveVotes >= 0);
ALTER TABLE proposal_milestones ADD CONSTRAINT chk_proposal_milestones_neg_votes CHECK (negativeVotes >= 0);

-- TRANSACTIONS: amount must be positive
ALTER TABLE transactions ADD CONSTRAINT chk_transactions_amount CHECK (amount > 0);

-- INVESTMENTS: amount must be positive
ALTER TABLE investments ADD CONSTRAINT chk_investments_amount CHECK (amount > 0);

-- PROJECT CHANGE REQUESTS: vote counts non-negative
ALTER TABLE project_change_requests ADD CONSTRAINT chk_pcr_pos_votes CHECK (positiveVotes >= 0);
ALTER TABLE project_change_requests ADD CONSTRAINT chk_pcr_neg_votes CHECK (negativeVotes >= 0);

-- BUDGET PROPOSALS: unique constraint per project per company
ALTER TABLE budget_proposals ADD CONSTRAINT uk_budget_proposals_project_company UNIQUE (projectId, companyId);

-- SKILLS: unique constraint on name (already in JPA @Column(unique=true), enforce at DB level)
ALTER TABLE skills ADD CONSTRAINT uk_skills_name UNIQUE (name);

-- NOT NULL constraints for required fields
ALTER TABLE users MODIFY COLUMN fullName VARCHAR(255) NOT NULL;
ALTER TABLE users MODIFY COLUMN country VARCHAR(255) NOT NULL;
ALTER TABLE users MODIFY COLUMN province VARCHAR(255) NOT NULL;
ALTER TABLE users MODIFY COLUMN locality VARCHAR(255) NOT NULL;
ALTER TABLE users MODIFY COLUMN address VARCHAR(255) NOT NULL;

ALTER TABLE projects MODIFY COLUMN title VARCHAR(255) NOT NULL;
ALTER TABLE projects MODIFY COLUMN status VARCHAR(50) NOT NULL;

ALTER TABLE budget_proposals MODIFY COLUMN amount DECIMAL(19,4) NOT NULL;

ALTER TABLE milestones MODIFY COLUMN name VARCHAR(255) NOT NULL;
ALTER TABLE milestones MODIFY COLUMN project_id BIGINT NOT NULL;

ALTER TABLE proposal_milestones MODIFY COLUMN proposal_id BIGINT NOT NULL;
ALTER TABLE proposal_milestones MODIFY COLUMN amount DECIMAL(19,4) NOT NULL;

ALTER TABLE investments MODIFY COLUMN amount DECIMAL(19,4) NOT NULL;
ALTER TABLE investments MODIFY COLUMN project_id BIGINT NOT NULL;

-- -----------------------------------------------------------------------------
-- 4. AUDIT FIELDS
--    Add createdAt/updatedAt to tables missing them
-- -----------------------------------------------------------------------------

-- TRANSACTIONS: already has createdAt/updatedAt in JPA, ensure DB defaults
ALTER TABLE transactions MODIFY COLUMN createdAt DATETIME DEFAULT CURRENT_TIMESTAMP NOT NULL;
ALTER TABLE transactions MODIFY COLUMN updatedAt DATETIME DEFAULT CURRENT_TIMESTAMP NOT NULL;

-- INVESTMENTS: add audit fields (not present in entity)
ALTER TABLE investments ADD COLUMN createdAt DATETIME DEFAULT CURRENT_TIMESTAMP NOT NULL AFTER timestamp;
ALTER TABLE investments ADD COLUMN updatedAt DATETIME DEFAULT CURRENT_TIMESTAMP NOT NULL AFTER createdAt;

-- EMPLOYMENTS: add audit fields
ALTER TABLE employments ADD COLUMN createdAt DATETIME DEFAULT CURRENT_TIMESTAMP NOT NULL AFTER isValidated;
ALTER TABLE employments ADD COLUMN updatedAt DATETIME DEFAULT CURRENT_TIMESTAMP NOT NULL AFTER createdAt;

-- PROPOSAL MILESTONES: add updatedAt
ALTER TABLE proposal_milestones ADD COLUMN updatedAt DATETIME DEFAULT CURRENT_TIMESTAMP NOT NULL AFTER completionDate;

-- MILESTONES: add audit fields
ALTER TABLE milestones ADD COLUMN createdAt DATETIME DEFAULT CURRENT_TIMESTAMP NOT NULL AFTER status;
ALTER TABLE milestones ADD COLUMN updatedAt DATETIME DEFAULT CURRENT_TIMESTAMP NOT NULL AFTER createdAt;

-- BUDGET PROPOSALS: add audit fields
ALTER TABLE budget_proposals ADD COLUMN createdAt DATETIME DEFAULT CURRENT_TIMESTAMP NOT NULL AFTER votes;
ALTER TABLE budget_proposals ADD COLUMN updatedAt DATETIME DEFAULT CURRENT_TIMESTAMP NOT NULL AFTER createdAt;

-- PROJECT CHANGE REQUESTS: updatedAt (already has createdAt)
ALTER TABLE project_change_requests ADD COLUMN updatedAt DATETIME DEFAULT CURRENT_TIMESTAMP NOT NULL AFTER createdAt;

-- SKILLS: add audit fields
ALTER TABLE skills ADD COLUMN createdAt DATETIME DEFAULT CURRENT_TIMESTAMP NOT NULL AFTER category;
ALTER TABLE skills ADD COLUMN updatedAt DATETIME DEFAULT CURRENT_TIMESTAMP NOT NULL AFTER createdAt;

-- -----------------------------------------------------------------------------
-- 5. SOFT DELETE FIELDS
--    Add deletedAt for critical entities (users, projects)
-- -----------------------------------------------------------------------------

ALTER TABLE users ADD COLUMN deletedAt DATETIME DEFAULT NULL AFTER updatedAt;

-- Indexes on soft-delete columns for filtered queries
CREATE INDEX idx_users_deleted ON users (deletedAt);

-- =============================================================================
-- END V6 MIGRATION
-- =============================================================================
