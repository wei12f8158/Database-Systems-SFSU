-- Example Rollback File
-- This demonstrates the rollback_migration functionality

-- Remove the index
DROP INDEX idx_author_id ON blog_posts;

-- Remove the sample data
DELETE FROM blog_posts WHERE author_id = 1;

-- Drop the table
DROP TABLE IF EXISTS blog_posts; 