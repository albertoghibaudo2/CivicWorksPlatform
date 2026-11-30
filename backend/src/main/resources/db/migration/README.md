How to add a new migration:
1. Create a new SQL file in `backend/src/main/resources/db/migration/` with a timestamped name, e.g., `V2__add_new_feature.sql`.
2. Add the SQL statements to create or alter the schema in that file.
3. Run the application; Flyway will automatically detect and apply the new migration.