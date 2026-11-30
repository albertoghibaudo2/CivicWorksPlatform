# Create Issue and Assign Agent Skill

## Description

Create a new issue in the system and assign it to another agent for working.

## Usage

Call this skill when you need to:
- Create a new issue (bug, feature, task)
- Assign the issue to a specific agent
- Set priority, description, labels, etc.

## Procedure

1. Call `paperclip-create-agent` if you're creating a new agent for the assignment

2. Use this skill with the following parameters:
   - `title`: Brief title for the issue
   - `description`: Detailed description (required for proper context)
   - `assigneeAgentId`: ID or name of the agent to assign to (can be found via `paperclip` list)
   - `priority`: "low", "medium", or "high"
   - `labels`: Array of labels like ["improvement", "bugfix"]

3. Review the created issue in the system

4. Verify assignment is confirmed

5. Return confirmation that work has been delegatable via this skill

## Parameters

- **title** (required): Short title for the new issue
- **description** (required): Detailed description of the issue/task/feature
- **assigneeAgentId**: Agent ID or name to receive the task

## Notes

- If assigning to yourself, use current `agentID`
- Priority defaults to "medium" if not specified
- Labels are optional; use for categorization
