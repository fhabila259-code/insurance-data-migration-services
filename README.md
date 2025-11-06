# Insurance Data Migration Services

This project implements a Clarity contract for coordinating insurance data migrations between legacy and modern systems. The platform tracks every phase of the migration lifecycle from initial data extraction through final validation, providing transparency and audit trails for complex insurance system conversions.

**Migration Workflow**

Projects start with source and target system definitions plus estimated record counts. Data extractions log the methods used and volumes processed. Field mappings document transformation rules between source and target schemas with validation checkpoints. Test executions capture pass/fail metrics across various test types. Validation results track accuracy percentages and issue resolution status.

**Key Implementation Choices**

The create-project function increments a global counter for platform-wide statistics. Field mappings implement dual authorization where either the mapper or contract owner can validate, supporting peer review workflows. Test executions separate passed and failed counts for detailed success tracking. Validation results start unresolved by default with explicit resolution marking. All timestamps use stacks-block-height for immutable audit trails.
