create database Fitness_Tracker;
use Fitness_Tracker;

-- Create Tables
CREATE TABLE Users (
    user_id INT PRIMARY KEY AUTO_INCREMENT,
    username VARCHAR(50) UNIQUE NOT NULL,
    email VARCHAR(100) UNIQUE NOT NULL,
    password_hash VARCHAR(255) NOT NULL,
    date_of_birth DATE,
    height DECIMAL(5,2),
    initial_weight DECIMAL(5,2),
    fitness_goal TEXT,
    goal_target DECIMAL(5,2),
    is_premium BOOLEAN DEFAULT FALSE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);



CREATE TABLE Workout_logs (
    log_id INT PRIMARY KEY AUTO_INCREMENT,
    user_id INT,
    workout_date DATE NOT NULL,
    total_duration INT,
    total_calories_burned INT,
    notes TEXT,
    FOREIGN KEY (user_id) REFERENCES Users(user_id)
);

CREATE TABLE Exercises (
    exercise_id INT PRIMARY KEY AUTO_INCREMENT,
    log_id INT,
    name VARCHAR(100) NOT NULL,
    muscle_group VARCHAR(50),
    sets INT,
    reps INT,
    weight_used DECIMAL(5,2),
    duration INT,
    intensity VARCHAR(20),
    FOREIGN KEY (log_id) REFERENCES Workout_logs(log_id)
);

CREATE TABLE Wearable_device_integration (
    device_id INT PRIMARY KEY AUTO_INCREMENT,
    user_id INT UNIQUE,
    device_type VARCHAR(100) NOT NULL,
    device_identifier VARCHAR(255) UNIQUE NOT NULL,
    connected_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES Users(user_id)
);

CREATE TABLE Daily_activities (
    activity_id INT PRIMARY KEY AUTO_INCREMENT,
    user_id INT,
    activity_date DATE NOT NULL,
    total_steps INT DEFAULT 0,
    total_calories_burned INT DEFAULT 0,
    sleep_duration DECIMAL(4,2),
    avg_heart_rate INT,
    synced_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES Users(user_id),
    UNIQUE KEY unique_user_date (user_id, activity_date)
);

CREATE TABLE Personalized_fitness (
    recommendation_id INT PRIMARY KEY AUTO_INCREMENT,
    user_id INT,
    generated_date DATE DEFAULT (CURDATE()),
    type VARCHAR(50),
    message TEXT NOT NULL,
    is_completed BOOLEAN DEFAULT FALSE,
    FOREIGN KEY (user_id) REFERENCES Users(user_id)
);

CREATE TABLE Subscription_premium_features (
    subscription_id INT PRIMARY KEY AUTO_INCREMENT,
    user_id INT UNIQUE,
    plan_type VARCHAR(50) NOT NULL,
    start_date DATE NOT NULL,
    end_date DATE NOT NULL,
    auto_renew BOOLEAN DEFAULT TRUE,
    FOREIGN KEY (user_id) REFERENCES Users(user_id)
);

CREATE TABLE Nutritional_tracking (
    entry_id INT PRIMARY KEY AUTO_INCREMENT,
    user_id INT,
    entry_date DATE NOT NULL,
    meal_type VARCHAR(20),
    food_item VARCHAR(255) NOT NULL,
    calories INT,
    protein_g DECIMAL(5,1),
    carbs_g DECIMAL(5,1),
    fats_g DECIMAL(5,1),
    FOREIGN KEY (user_id) REFERENCES Users(user_id)
);

CREATE TABLE Leaderboards_and_challenges (
    challenge_id INT PRIMARY KEY AUTO_INCREMENT,
    challenge_name VARCHAR(100) NOT NULL,
    metric VARCHAR(50) NOT NULL,
    target_value INT NOT NULL,
    start_date DATE NOT NULL,
    end_date DATE NOT NULL
);

CREATE TABLE User_Challenges (
    user_id INT,
    challenge_id INT,
    current_progress INT DEFAULT 0,
    PRIMARY KEY (user_id, challenge_id),
    FOREIGN KEY (user_id) REFERENCES Users(user_id),
    FOREIGN KEY (challenge_id) REFERENCES Leaderboards_and_challenges(challenge_id)
);

CREATE TABLE Emergency_alerts (
    alert_id INT PRIMARY KEY AUTO_INCREMENT,
    user_id INT,
    trigger_timestamp TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    metric_type VARCHAR(50) NOT NULL,
    metric_value INT NOT NULL,
    resolved BOOLEAN DEFAULT FALSE,
    resolved_notes TEXT,
    FOREIGN KEY (user_id) REFERENCES Users(user_id)
);

CREATE TABLE Progress_visualization (
    progress_id INT PRIMARY KEY AUTO_INCREMENT,
    user_id INT,
    log_date DATE NOT NULL,
    weight DECIMAL(5,2),
    body_fat_percentage DECIMAL(4,2),
    muscle_mass_kg DECIMAL(5,2),
    measurement_notes TEXT,
    FOREIGN KEY (user_id) REFERENCES Users(user_id),
    UNIQUE KEY unique_user_metric_date (user_id, log_date)
);

INSERT INTO Users (username, email, password_hash, date_of_birth, height, initial_weight, fitness_goal, goal_target, is_premium) VALUES
('john_doe', 'john@email.com', 'hash1', '1990-05-15', 175.5, 80.0, 'Weight Loss', 70.0, TRUE),
('jane_smith', 'jane@email.com', 'hash2', '1985-08-22', 162.0, 65.0, 'Muscle Gain', 70.0, FALSE),
('mike_wilson', 'mike@email.com', 'hash3', '1992-12-10', 180.0, 95.0, 'Weight Loss', 85.0, TRUE),
('sara_jones', 'sara@email.com', 'hash4', '1988-03-30', 168.0, 60.0, 'Maintenance', 60.0, FALSE),
('tom_brown', 'tom@email.com', 'hash5', '1995-07-18', 178.0, 82.0, 'Endurance', 78.0, TRUE),
('emily_davis', 'emily@email.com', 'hash6', '1993-04-12', 165.0, 58.0, 'Weight Loss', 55.0, FALSE),
('david_lee', 'david@email.com', 'hash7', '1987-11-05', 182.0, 88.0, 'Muscle Gain', 95.0, TRUE),
('lisa_wang', 'lisa@email.com', 'hash8', '1991-09-20', 160.0, 62.0, 'Endurance', 58.0, FALSE),
('alex_chen', 'alex@email.com', 'hash9', '1989-06-25', 176.0, 75.0, 'Weight Loss', 70.0, TRUE),
('sophia_kim', 'sophia@email.com', 'hash10', '1994-02-14', 163.0, 68.0, 'Maintenance', 68.0, FALSE);

-- Insert 10 Workout_logs (spread across different dates for task analysis)
INSERT INTO Workout_logs (user_id, workout_date, total_duration, total_calories_burned, notes) VALUES
(1, '2024-01-15', 60, 450, 'Morning workout'),
(1, '2024-01-17', 45, 320, 'Evening session'),
(2, '2024-01-16', 75, 550, 'Strength training'),
(3, '2024-01-14', 30, 250, 'Quick cardio'),
(4, '2024-01-18', 90, 600, 'Yoga class'),
(5, '2024-02-19', 50, 400, 'Swimming'),
(6, '2024-03-12', 40, 300, 'Evening run'),
(7, '2024-01-11', 60, 400, 'Weight training'),
(8, '2024-05-13', 45, 350, 'Cycling'),
(9, '2024-06-10', 30, 200, 'Stretching'),
(1,'2025-09-02', 56,450,'Cycling');

-- Insert 10 Exercises
INSERT INTO Exercises (log_id, name, muscle_group, sets, reps, weight_used, duration, intensity) VALUES
(1, 'Bench Press', 'Chest', 4, 10, 70.0, NULL, 'High'),
(1, 'Squats', 'Legs', 4, 12, 80.0, NULL, 'High'),
(2, 'Running', 'Cardio', NULL, NULL, NULL, 45, 'Medium'),
(3, 'Deadlift', 'Back', 5, 8, 100.0, NULL, 'High'),
(4, 'Cycling', 'Cardio', NULL, NULL, NULL, 30, 'Medium'),
(5, 'Sun Salutation', 'Full Body', NULL, NULL, NULL, 90, 'Low'),
(6, 'Freestyle', 'Full Body', NULL, NULL, NULL, 50, 'High'),
(7, 'Running', 'Cardio', NULL, NULL, NULL, 40, 'Medium'),
(8, 'Bench Press', 'Chest', 3, 12, 60.0, NULL, 'Medium'),
(9, 'Cycling', 'Cardio', NULL, NULL, NULL, 45, 'High');

-- Insert 10 Wearable_device_integration
INSERT INTO Wearable_device_integration (user_id, device_type, device_identifier) VALUES
(1, 'Fitbit Charge 5', 'fitbit_12345'),
(2, 'Apple Watch Series 8', 'apple_67890'),
(3, 'Garmin Forerunner', 'garmin_54321'),
(4, 'Samsung Galaxy Watch', 'samsung_98765'),
(5, 'Fitbit Versa 3', 'fitbit_11111'),
(6, 'Apple Watch SE', 'apple_22222'),
(7, 'Garmin Venu 2', 'garmin_33333'),
(8, 'Xiaomi Mi Band', 'xiaomi_44444'),
(9, 'Huawei Watch', 'huawei_55555'),
(10, 'Amazfit Bip', 'amazfit_66666');

-- Insert 10 Daily_activities (with specific step counts for tasks)
INSERT INTO Daily_activities (user_id, activity_date, total_steps, total_calories_burned, sleep_duration, avg_heart_rate) VALUES
(1, '2024-01-19', 12500, 2800, 7.5, 72),   -- >10k steps
(1, '2024-01-28', 9800, 2500, 6.8, 75),    -- <10k steps
(2, '2024-02-09', 8500, 2200, 8.2, 68),    -- <10k steps
(3, '2024-01-19', 12000, 3000, 7.0, 80),   -- >10k steps
(4, '2024-04-17', 7500, 1800, 7.8, 70),    -- <10k steps
(5, '2024-05-29', 15000, 3200, 6.5, 85),   -- >10k steps
(6, '2024-08-29', 5000, 1500, 7.2, 65),    -- <10k steps
(7, '2025-01-19', 11000, 2600, 7.1, 78),   -- >10k steps
(8, '2025-01-29', 9200, 2300, 7.9, 70),    -- <10k steps
(9, '2025-01-30', 13000, 2900, 6.9, 82),   -- >10k steps
(10,'2025-09-09',11000,2400,7,89), -- > 10k steps
(5, '2025-08-19', 12500, 1400, 8, 83);-- >10K steps



-- Insert 10 Personalized_fitness
INSERT INTO Personalized_fitness (user_id, type, message, is_completed) VALUES
(1, 'Workout', 'Increase cardio to 30 mins daily', FALSE),
(2, 'Nutrition', 'Add more protein to your diet', TRUE),
(3, 'Recovery', 'Take rest day tomorrow', FALSE),
(4, 'Workout', 'Start with light yoga sessions', FALSE),
(5, 'Nutrition', 'Reduce carb intake in evenings', TRUE),
(6, 'Workout', 'Focus on strength training', FALSE),
(7, 'Nutrition', 'Increase calorie intake for muscle gain', TRUE),
(8, 'Recovery', 'Get 8 hours of sleep nightly', FALSE),
(9, 'Workout', 'Add interval training', FALSE),
(10, 'Nutrition', 'Track macro nutrients', TRUE);

-- Insert 10 Subscription_premium_features
INSERT INTO Subscription_premium_features (user_id, plan_type, start_date, end_date) VALUES
(1, 'Annual', '2024-01-01', '2024-12-31'),      -- Active
(2, 'Monthly', '2024-01-01', '2024-01-31'),     -- Expired
(3, 'Monthly', '2024-01-15', '2024-02-15'),     -- Active
(4, 'Quarterly', '2024-01-01', '2024-03-31'),   -- Active
(5, 'Annual', '2023-06-01', '2024-05-31'),      -- Active
(6, 'Monthly', '2023-12-01', '2023-12-31'),     -- Expired
(7, 'Quarterly', '2024-01-01', '2024-03-31'),   -- Active
(8, 'Monthly', '2023-11-01', '2023-11-30'),     -- Expired
(9, 'Annual', '2024-01-01', '2024-12-31'),      -- Active
(10, 'Monthly', '2023-12-15', '2024-01-15');    -- Expired

-- Insert 10 Nutritional_tracking
INSERT INTO Nutritional_tracking (user_id, entry_date, meal_type, food_item, calories, protein_g, carbs_g, fats_g) VALUES
(1, '2024-01-19', 'Breakfast', 'Oatmeal with banana', 350, 10.0, 60.0, 5.0),
(1, '2024-02-09', 'Lunch', 'Chicken salad', 450, 35.0, 20.0, 15.0),
(2, '2024-03-29', 'Dinner', 'Salmon with vegetables', 500, 40.0, 25.0, 20.0),
(3, '2024-04-14', 'Breakfast', 'Eggs and toast', 400, 20.0, 35.0, 15.0),
(4, '2024-05-19', 'Snack', 'Protein shake', 200, 25.0, 5.0, 2.0),
(5, '2024-06-09', 'Lunch', 'Tuna sandwich', 450, 30.0, 40.0, 15.0),
(6, '2024-07-29', 'Dinner', 'Vegetable stir fry', 380, 15.0, 45.0, 12.0),
(7, '2024-08-19', 'Breakfast', 'Greek yogurt with berries', 280, 25.0, 20.0, 8.0),
(8, '2025-01-19', 'Lunch', 'Quinoa bowl', 420, 18.0, 55.0, 10.0),
(9, '2025-02-19', 'Dinner', 'Grilled chicken with sweet potato', 480, 40.0, 35.0, 18.0);

-- Insert 10 Leaderboards_and_challenges
INSERT INTO Leaderboards_and_challenges (challenge_name, metric, target_value, start_date, end_date) VALUES
('10K Steps Daily', 'steps', 10000, '2024-01-01', '2024-01-31'),
('30 Day Workout', 'workouts', 30, '2024-01-01', '2024-01-31'),
('Sleep Challenge', 'sleep_hours', 56, '2024-01-01', '2024-01-31'),
('Cardio Master', 'cardio_minutes', 300, '2024-01-01', '2024-01-31'),
('Strength Builder', 'strength_sessions', 20, '2024-01-01', '2024-01-31'),
('Weight Loss', 'pounds_lost', 10, '2024-01-01', '2024-01-31'),
('Hydration', 'water_cups', 200, '2024-01-01', '2024-01-31'),
('Flexibility', 'yoga_sessions', 15, '2024-01-01', '2024-01-31'),
('Consistency', 'active_days', 25, '2024-01-01', '2024-01-31'),
('Endurance', 'running_miles', 50, '2024-01-01', '2024-01-31');

-- Insert 10 User_Challenges (multiple per user for task 14)
INSERT INTO User_Challenges (user_id, challenge_id, current_progress) VALUES
(1, 1, 12500), (1, 2, 15), (1, 3, 35),      -- User 1 in 3 challenges
(2, 1, 8500), (2, 4, 120),                  -- User 2 in 2 challenges
(3, 1, 12000), (3, 2, 20), (3, 3, 35), (3, 5, 12),  -- User 3 in 4 challenges
(4, 1, 7500),                               -- User 4 in 1 challenge
(5, 1, 15000), (5, 2, 25), (5, 6, 5),       -- User 5 in 3 challenges
(6, 1, 5000), (6, 7, 150),                  -- User 6 in 2 challenges
(7, 1, 11000), (7, 2, 18), (7, 8, 8),       -- User 7 in 3 challenges
(8, 1, 9200),                               -- User 8 in 1 challenge
(9, 1, 13000), (9, 2, 22), (9, 9, 18),      -- User 9 in 3 challenges
(10, 1, 8000), (10, 10, 35);                -- User 10 in 2 challenges

-- Insert 10 Emergency_alerts
INSERT INTO Emergency_alerts (user_id, metric_type, metric_value, resolved) VALUES
(3, 'Heart Rate', 180, FALSE),      -- High heart rate
(5, 'Heart Rate', 190, TRUE),       -- High heart rate (resolved)
(1, 'Heart Rate', 175, FALSE),      -- High heart rate
(7, 'Heart Rate', 185, FALSE),      -- High heart rate
(9, 'Heart Rate', 178, TRUE),       -- High heart rate (resolved)
(2, 'Blood Pressure', 150, FALSE),  -- High BP
(4, 'Oxygen', 88, FALSE),           -- Low oxygen
(6, 'Heart Rate', 182, FALSE),      -- High heart rate
(8, 'Temperature', 39.5, TRUE),     -- High temp (resolved)
(10, 'Heart Rate', 188, FALSE);     -- High heart rate

-- Insert 10 Progress_visualization
INSERT INTO Progress_visualization (user_id, log_date, weight, body_fat_percentage, muscle_mass_kg) VALUES
(1, '2024-01-01', 80.0, 25.0, 35.0),
(1, '2024-01-19', 78.5, 24.0, 36.0),
(2, '2024-01-01', 65.0, 22.0, 28.0),
(2, '2024-01-19', 64.0, 21.5, 28.5),
(3, '2024-01-01', 95.0, 30.0, 38.0),
(3, '2024-01-19', 92.0, 28.5, 39.0),
(4, '2024-01-01', 60.0, 20.0, 25.0),
(4, '2024-01-19', 59.5, 19.8, 25.5),
(5, '2024-01-01', 82.0, 24.5, 36.5),
(5, '2024-01-19', 80.5, 23.8, 37.2);
