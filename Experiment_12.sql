-- Experiment 12: Session variables, stored procedures and cursors
-- Run the setup and CREATE PROCEDURE blocks only once on a new practice database.
-- If library_lab is already set up, skip those blocks and run the lookup/CALL queries.

-- Database setup
CREATE DATABASE library_lab;
USE library_lab;

CREATE TABLE books (
    book_id INT PRIMARY KEY,
    title VARCHAR(100) NOT NULL,
    price DECIMAL(10,2),
    stock INT NOT NULL
);

INSERT INTO books (book_id, title, price, stock)
VALUES
(101, 'Database Systems', 85.50, 5),
(102, 'Intro to SQL', 45.00, 3),
(103, 'Data Structures', 60.00, 2),
(201, 'SQL Basics', 32.00, 8),
(202, 'Database Design', 28.00, 4),
(203, 'Learning MySQL', 28.00, 6);

SELECT * FROM books ORDER BY book_id;

-- Task 1: Session variables and SELECT INTO
USE library_lab;

SET @book_id = 101;
SET @title = NULL, @price = NULL, @stock = NULL;

SELECT title, price, stock
INTO @title, @price, @stock
FROM books
WHERE book_id = @book_id;

SELECT @book_id AS book_id,
       @title AS title,
       @price AS price,
       @stock AS stock;

-- Task 2: Stored procedure for a book lookup
DELIMITER //

CREATE PROCEDURE e12_book_lookup(IN p_book_id INT)
BEGIN
    DECLARE v_title VARCHAR(100);
    DECLARE v_price DECIMAL(10,2);
    DECLARE v_stock INT;
    DECLARE v_found BOOLEAN DEFAULT TRUE;

    DECLARE CONTINUE HANDLER FOR NOT FOUND
        SET v_found = FALSE;

    SELECT title, price, stock
    INTO v_title, v_price, v_stock
    FROM books
    WHERE book_id = p_book_id;

    IF v_found THEN
        SELECT p_book_id AS book_id,
               v_title AS title,
               v_price AS price,
               v_stock AS stock;
    ELSE
        SELECT p_book_id AS book_id,
               'Book not found' AS message;
    END IF;
END //

DELIMITER ;

CALL e12_book_lookup(101);
CALL e12_book_lookup(999);

-- Task 3: Cursor procedure
DELIMITER //

CREATE PROCEDURE e12_book_cursor()
BEGIN
    DECLARE done BOOLEAN DEFAULT FALSE;
    DECLARE v_stock INT;
    DECLARE total_titles INT DEFAULT 0;
    DECLARE total_copies INT DEFAULT 0;

    DECLARE cur CURSOR FOR
        SELECT stock FROM books;

    DECLARE CONTINUE HANDLER FOR NOT FOUND
        SET done = TRUE;

    OPEN cur;

    read_books: LOOP
        FETCH cur INTO v_stock;

        IF done THEN
            LEAVE read_books;
        END IF;

        SET total_titles = total_titles + 1;
        SET total_copies = total_copies + v_stock;
    END LOOP;

    CLOSE cur;

    SELECT total_titles, total_copies;
END //

DELIMITER ;

CALL e12_book_cursor();

-- Verify the cursor result with aggregate functions
SELECT COUNT(*) AS total_titles,
       SUM(stock) AS total_copies
FROM books;
