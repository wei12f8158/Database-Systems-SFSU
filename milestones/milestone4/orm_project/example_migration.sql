-- Example Migration File
-- This demonstrates the apply_migration and rollback_migration functionality

-- Create a new table for blog posts
CREATE TABLE IF NOT EXISTS blog_posts (
    id INT PRIMARY KEY AUTO_INCREMENT,
    title VARCHAR(255) NOT NULL,
    content TEXT,
    author_id INT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
);

-- Add some sample data
INSERT INTO blog_posts (title, content, author_id) VALUES 
('First Post', 'This is the first blog post content.', 1),
('Second Post', 'This is the second blog post content.', 1);

-- Add an index for better performance
CREATE INDEX idx_author_id ON blog_posts(author_id); 