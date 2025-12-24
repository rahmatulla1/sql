CREATE DATABASE trigger_demo;
\c trigger_demo;




CREATE TABLE users (
    id SERIAL PRIMARY KEY,
    name VARCHAR(40),
    age INT
);

CREATE TABLE persons (
    id SERIAL PRIMARY KEY,
    name VARCHAR(40),
    age INT
);

CREATE TABLE posts (
    id SERIAL PRIMARY KEY,
    title VARCHAR(100),
    content TEXT,
    updated_at TIMESTAMP
);

CREATE TABLE user_logs (
    id SERIAL PRIMARY KEY,
    user_id INT,
    deleted_at TIMESTAMP
);




CREATE OR REPLACE FUNCTION hello_trigger()
RETURNS TRIGGER AS $$
BEGIN
    RAISE NOTICE 'New user added: %', NEW.name;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_hello
AFTER INSERT ON users
FOR EACH ROW
EXECUTE FUNCTION hello_trigger();




CREATE OR REPLACE FUNCTION check_age()
RETURNS TRIGGER AS $$
BEGIN
    IF NEW.age < 0 THEN
        RAISE EXCEPTION 'Age cannot be negative';
    END IF;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_check_age
BEFORE INSERT OR UPDATE ON persons
FOR EACH ROW
EXECUTE FUNCTION check_age();




CREATE OR REPLACE FUNCTION set_updated_time()
RETURNS TRIGGER AS $$
BEGIN
    NEW.updated_at = now();
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_updated_at
BEFORE UPDATE ON posts
FOR EACH ROW
EXECUTE FUNCTION set_updated_time();




CREATE OR REPLACE FUNCTION log_user_delete()
RETURNS TRIGGER AS $$
BEGIN
    INSERT INTO user_logs(user_id, deleted_at)
    VALUES (OLD.id, now());
    RETURN OLD;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_user_delete
AFTER DELETE ON users
FOR EACH ROW
EXECUTE FUNCTION log_user_delete();




INSERT INTO users (name, age)
VALUES ('Ali', 25);




INSERT INTO persons (name, age)
VALUES ('Vali', 30);



INSERT INTO posts (title, content)
VALUES ('First post', 'Hello world');

UPDATE posts
SET content = 'Updated text'
WHERE id = 1;



DELETE FROM users WHERE id = 1;




SELECT * FROM users;
SELECT * FROM persons;
SELECT * FROM posts;
SELECT * FROM user_logs;
