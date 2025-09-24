-- Library Management System Database

-- Create the database
DROP DATABASE IF EXISTS library_management;
CREATE DATABASE library_management;
USE library_management;

-- 1. Members table - stores library member information
CREATE TABLE members (
    member_id INT AUTO_INCREMENT PRIMARY KEY,
    first_name VARCHAR(50) NOT NULL,
    last_name VARCHAR(50) NOT NULL,
    email VARCHAR(100) UNIQUE NOT NULL,
    phone VARCHAR(20),
    address TEXT,
    membership_date DATE NOT NULL,
    membership_type ENUM('Student', 'Faculty', 'Public') DEFAULT 'Public',
    status ENUM('Active', 'Suspended', 'Inactive') DEFAULT 'Active',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
);

-- 2. Authors table - stores book author information
CREATE TABLE authors (
    author_id INT AUTO_INCREMENT PRIMARY KEY,
    first_name VARCHAR(50) NOT NULL,
    last_name VARCHAR(50) NOT NULL,
    birth_year INT,
    death_year INT,
    nationality VARCHAR(50),
    biography TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- 3. Publishers table - stores publisher information
CREATE TABLE publishers (
    publisher_id INT AUTO_INCREMENT PRIMARY KEY,
    publisher_name VARCHAR(100) UNIQUE NOT NULL,
    address TEXT,
    contact_email VARCHAR(100),
    contact_phone VARCHAR(20),
    established_year INT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- 4. Categories table - stores book categories/genres
CREATE TABLE categories (
    category_id INT AUTO_INCREMENT PRIMARY KEY,
    category_name VARCHAR(50) UNIQUE NOT NULL,
    description TEXT,
    parent_category_id INT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (parent_category_id) REFERENCES categories(category_id) ON DELETE SET NULL
);

-- 5. Books table - stores book information
CREATE TABLE books (
    book_id INT AUTO_INCREMENT PRIMARY KEY,
    isbn VARCHAR(20) UNIQUE NOT NULL,
    title VARCHAR(200) NOT NULL,
    edition VARCHAR(20),
    publication_year INT,
    publisher_id INT NOT NULL,
    category_id INT NOT NULL,
    total_pages INT,
    language VARCHAR(30) DEFAULT 'English',
    description TEXT,
    price DECIMAL(10,2),
    total_copies INT DEFAULT 1,
    available_copies INT DEFAULT 1,
    location VARCHAR(100),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (publisher_id) REFERENCES publishers(publisher_id) ON DELETE RESTRICT,
    FOREIGN KEY (category_id) REFERENCES categories(category_id) ON DELETE RESTRICT
);

-- 6. Book-Authors junction table (Many-to-Many relationship)
CREATE TABLE book_authors (
    book_author_id INT AUTO_INCREMENT PRIMARY KEY,
    book_id INT NOT NULL,
    author_id INT NOT NULL,
    contribution_type ENUM('Primary', 'Co-author', 'Editor', 'Translator') DEFAULT 'Primary',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    UNIQUE KEY unique_book_author (book_id, author_id),
    FOREIGN KEY (book_id) REFERENCES books(book_id) ON DELETE CASCADE,
    FOREIGN KEY (author_id) REFERENCES authors(author_id) ON DELETE CASCADE
);

-- 7. Borrowing transactions table
CREATE TABLE borrowing_transactions (
    transaction_id INT AUTO_INCREMENT PRIMARY KEY,
    member_id INT NOT NULL,
    book_id INT NOT NULL,
    borrow_date DATE NOT NULL,
    due_date DATE NOT NULL,
    return_date DATE NULL,
    status ENUM('Borrowed', 'Returned', 'Overdue', 'Lost') DEFAULT 'Borrowed',
    late_fee DECIMAL(8,2) DEFAULT 0.00,
    notes TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (member_id) REFERENCES members(member_id) ON DELETE RESTRICT,
    FOREIGN KEY (book_id) REFERENCES books(book_id) ON DELETE RESTRICT
);

-- 8. Reservations table - for book reservations
CREATE TABLE reservations (
    reservation_id INT AUTO_INCREMENT PRIMARY KEY,
    member_id INT NOT NULL,
    book_id INT NOT NULL,
    reservation_date DATE NOT NULL,
    reservation_status ENUM('Active', 'Fulfilled', 'Cancelled') DEFAULT 'Active',
    priority INT DEFAULT 1,
    expiry_date DATE NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (member_id) REFERENCES members(member_id) ON DELETE CASCADE,
    FOREIGN KEY (book_id) REFERENCES books(book_id) ON DELETE CASCADE
);

-- 9. Fines table - tracks member fines
CREATE TABLE fines (
    fine_id INT AUTO_INCREMENT PRIMARY KEY,
    member_id INT NOT NULL,
    transaction_id INT NULL,
    amount DECIMAL(8,2) NOT NULL,
    reason ENUM('Late Return', 'Lost Book', 'Damage', 'Other') NOT NULL,
    fine_date DATE NOT NULL,
    paid_date DATE NULL,
    status ENUM('Pending', 'Paid', 'Waived') DEFAULT 'Pending',
    description TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (member_id) REFERENCES members(member_id) ON DELETE CASCADE,
    FOREIGN KEY (transaction_id) REFERENCES borrowing_transactions(transaction_id) ON DELETE SET NULL
);

-- 10. Library staff table
CREATE TABLE staff (
    staff_id INT AUTO_INCREMENT PRIMARY KEY,
    first_name VARCHAR(50) NOT NULL,
    last_name VARCHAR(50) NOT NULL,
    email VARCHAR(100) UNIQUE NOT NULL,
    phone VARCHAR(20),
    position VARCHAR(50) NOT NULL,
    department VARCHAR(50),
    hire_date DATE NOT NULL,
    salary DECIMAL(10,2),
    status ENUM('Active', 'Inactive', 'On Leave') DEFAULT 'Active',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- 11. Audit log table - tracks important system events
CREATE TABLE audit_log (
    log_id INT AUTO_INCREMENT PRIMARY KEY,
    action_type ENUM('INSERT', 'UPDATE', 'DELETE') NOT NULL,
    table_name VARCHAR(50) NOT NULL,
    record_id INT NOT NULL,
    user_type ENUM('Member', 'Staff') NOT NULL,
    user_id INT NOT NULL,
    action_description TEXT,
    action_timestamp TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    ip_address VARCHAR(45)
);

-- Create indexes for better performance
CREATE INDEX idx_books_title ON books(title);
CREATE INDEX idx_books_isbn ON books(isbn);
CREATE INDEX idx_members_email ON members(email);
CREATE INDEX idx_transactions_due_date ON borrowing_transactions(due_date);
CREATE INDEX idx_transactions_status ON borrowing_transactions(status);
CREATE INDEX idx_reservations_status ON reservations(reservation_status);
CREATE INDEX idx_fines_status ON fines(status);

-- Insert sample data for demonstration
INSERT INTO categories (category_name, description) VALUES
('Fiction', 'Imaginative literature including novels and short stories'),
('Science Fiction', 'Fiction based on imagined future scientific or technological advances'),
('Mystery', 'Fiction involving suspense and crime solving'),
('Biography', 'Accounts of peoples lives'),
('Science', 'Books about scientific principles and discoveries'),
('History', 'Historical accounts and analysis');

INSERT INTO publishers (publisher_name, established_year) VALUES
('Penguin Random House', 2013),
('HarperCollins', 1817),
('Simon & Schuster', 1924),
('Macmillan', 1843);

INSERT INTO authors (first_name, last_name, birth_year, nationality) VALUES
('George', 'Orwell', 1903, 'British'),
('J.K.', 'Rowling', 1965, 'British'),
('Isaac', 'Asimov', 1920, 'American'),
('Agatha', 'Christie', 1890, 'British'),
('Charles', 'Dickens', 1812, 'British');

-- FIXED: Added membership_date to the INSERT statement
INSERT INTO members (first_name, last_name, email, membership_type, membership_date) VALUES
('John', 'Smith', 'john.smith@email.com', 'Student', '2024-01-15'),
('Sarah', 'Johnson', 'sarah.j@email.com', 'Faculty', '2023-11-20'),
('Mike', 'Brown', 'mike.brown@email.com', 'Public', '2024-02-01');

-- Display table creation confirmation
SELECT 'Library Management System database created successfully!' AS message;
SELECT COUNT(*) AS tables_created FROM information_schema.tables 
WHERE table_schema = 'library_management';

-- Show sample data inserted
SELECT 'Sample data inserted:' AS message;
SELECT publisher_name, established_year FROM publishers;
SELECT first_name, last_name, birth_year FROM authors;
SELECT first_name, last_name, membership_type, membership_date FROM members;