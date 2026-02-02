-- specific tasks

use fitness_tracker;

-- TASK 1: Retrieve a list of users who have completed at least 10,000 steps today
select u.username, D.total_steps from daily_activities D join users u on D.user_id= u.user_id where  DATE(synced_at) = CURRENT_DATE 
and total_steps > 10000;

-- TASK 2: Find the top 5 most commonly logged exercises in the past month.

SELECT e.name, COUNT(*) AS log_count FROM daily_activities d JOIN workout_logs w ON d.user_id = w.user_id
JOIN exercises e ON w.log_id = e.log_id WHERE d.activity_date >= CURRENT_DATE - INTERVAL 1 month 
GROUP BY e.name ORDER BY log_count DESC LIMIT 5;

-- TASK 3: List all users who have a BMI above 25 and have logged less than 30 minutes of exercise per week.
INSERT INTO workout_logs (user_id, workout_date, total_duration, total_calories_burned, notes) VALUES
(3,  CURDATE()-INTERVAL 7 DAY, 25, 550, 'Morning workout'),
(1,  CURDATE()-INTERVAL 7 DAY, 55, 320, 'Evening session');

SELECT u.username, u.BMI, 
       SUM(w.total_duration) AS total_weekly_minutes,
       COUNT(d.activity_date) AS activity_days
FROM users u
JOIN workout_logs w ON u.user_id = w.user_id
JOIN daily_activities d ON u.user_id = d.user_id
WHERE u.bmi > 25 and
  workout_date BETWEEN CURRENT_DATE - INTERVAL 7 DAY AND CURRENT_DATE and total_duration < 30 group by u.username, u.BMI;

-- TASK 4 : Retrieve the last 7 days of workout logs for a specific user.

SELECT u.username, w.log_id, w.user_id, w.workout_date, 
       w.total_duration, w.total_calories_burned, w.notes
FROM users u
JOIN workout_logs w ON w.user_id = u.user_id
WHERE w.workout_date BETWEEN CURRENT_DATE - INTERVAL 7 DAY AND CURRENT_DATE
  AND u.username = 'john_doe';
  
-- task5:Find users who have been inactive for more than a week and send them a reminder.

SELECT u.user_id, u.username, u.email
FROM Users u
LEFT JOIN (
    SELECT user_id, MAX(workout_date) AS last_workout
    FROM Workout_logs
    GROUP BY user_id
) wl ON u.user_id = wl.user_id
LEFT JOIN (
    SELECT user_id, MAX(activity_date) AS last_activity
    FROM Daily_activities
    GROUP BY user_id
) da ON u.user_id = da.user_id
WHERE GREATEST(IFNULL(wl.last_workout, '1900-01-01'), IFNULL(da.last_activity, '1900-01-01')) < CURDATE() - INTERVAL 7 DAY;

INSERT INTO Personalized_fitness (user_id, type, message)
SELECT u.user_id, 'Reminder', 'Hey there! We haven’t seen you in a while. Let’s get moving again!'
FROM Users u
LEFT JOIN (
    SELECT user_id, MAX(workout_date) AS last_workout
    FROM Workout_logs
    GROUP BY user_id
) wl ON u.user_id = wl.user_id
LEFT JOIN (
    SELECT user_id, MAX(activity_date) AS last_activity
    FROM Daily_activities
    GROUP BY user_id
) da ON u.user_id = da.user_id
WHERE GREATEST(IFNULL(wl.last_workout, '1900-01-01'), IFNULL(da.last_activity, '1900-01-01')) < CURDATE() - INTERVAL 7 DAY;
SELECT * FROM fitness_tracker.personalized_fitness;

-- task6:Identify the most popular workout category (e.g., strength, cardio,yoga).

SELECT category, COUNT(*) AS total FROM (
    SELECT 
        CASE
            WHEN name IN ('Bench Press', 'Squats', 'Deadlift', 'Weight training') THEN 'Strength'
            WHEN name IN ('Running', 'Cycling', 'Freestyle') THEN 'Cardio'
            WHEN name IN ('Sun Salutation') THEN 'Yoga'
            ELSE 'Other'
        END AS category
    FROM Exercises
) AS categorized
GROUP BY category
ORDER BY total DESC
LIMIT 1;


-- task7:Retrieve the average heart rate of a user for the past 24 hours.
select * from daily_activities;
SET foreign_key_checks = 0;

INSERT INTO daily_activities (user_id, activity_date, total_steps, avg_heart_rate) 
VALUES (33, CURDATE()-INTERVAL 1 DAY, 40000, 190),
(38, CURDATE()-INTERVAL 7 DAY, 40000, 190),
(39, CURDATE()-INTERVAL 1 DAY, 11000, 100),
(40, CURDATE()-INTERVAL 2 DAY, 10300, 195),
(41, CURDATE()-INTERVAL 3 DAY, 30000, 180);

SELECT user_id,AVG(avg_heart_rate) as average_heart_rate FROM daily_activities
WHERE user_id = 41  -- Replace with the desired user_id
    AND activity_date >= DATE_SUB(CURDATE(), INTERVAL 1 DAY)
    AND activity_date < CURDATE() + INTERVAL 1 DAY
GROUP BY user_id;

-- task8:List users who have set a weight loss goal but haven't logged any workouts in the last month.
INSERT INTO workout_logs (user_id, workout_date, total_duration, total_calories_burned, notes) VALUES
(5,'2025-09-15', 25, 550, 'Recent workout');

SELECT u.user_id,u.username,u.fitness_goal,u.goal_target,MAX(w.workout_date) as last_workout_date FROM Users u
LEFT JOIN workout_logs w ON u.user_id = w.user_id AND w.workout_date >= DATE_SUB('2025-09-02', INTERVAL 1 MONTH)
WHERE u.fitness_goal = 'Weight Loss'
GROUP BY u.user_id, u.username, u.fitness_goal, u.goal_target
HAVING MAX(w.workout_date) IS NULL OR MAX(w.workout_date) < DATE_SUB('2025-09-02', INTERVAL 1 MONTH);
 
-- task9:Find the total number of calories burned by all users in the past week.

SELECT IFNULL(workout.total_calories, 0) + IFNULL(activity.total_calories, 0) AS total_calories_burned_last_week FROM
(SELECT SUM(total_calories_burned) AS total_calories FROM workout_logs WHERE workout_date BETWEEN CURDATE() - INTERVAL 7 DAY AND CURDATE() - INTERVAL 1 DAY) AS workout,
(SELECT SUM(total_calories_burned) AS total_calories FROM daily_activities WHERE activity_date BETWEEN CURDATE() - INTERVAL 7 DAY AND CURDATE() - INTERVAL 1 DAY) AS activity;

-- task10:Identify users who logged workouts but did not complete their daily step target.
SELECT * FROM Daily_activities WHERE total_steps < 10000;

SELECT DISTINCT u.user_id, u.username FROM users u
JOIN workout_logs wl ON u.user_id = wl.user_id
JOIN daily_activities da ON u.user_id = da.user_id
WHERE da.total_steps < 10000;

-- task11:Retrieve sleep duration trends for a specific user over the past month.

SELECT activity_date,sleep_duration FROM daily_activities WHERE user_id =1 
AND activity_date BETWEEN CURDATE() - INTERVAL 1 MONTH AND CURDATE()
ORDER BY activity_date ASC;

-- task12:List all users who have an active premium subscription.

INSERT INTO Users (username, email, password_hash, date_of_birth, height, initial_weight, fitness_goal, goal_target, is_premium) VALUES
('black_wick', 'black@email.com', 'hash11', '1990-05-28', 179.5, 85.0, 'Weight Loss', 70.0, TRUE),
('jully_smith', 'jully@email.com', 'hash12', '1985-08-17', 182.0, 75.0, 'Muscle Gain', 70.0, FALSE);

INSERT INTO Subscription_premium_features (user_id, plan_type, start_date, end_date) VALUES
(11, 'Annual', CURDATE(),CURDATE()+INTERVAL 1 YEAR ),    
(12, 'Monthly', CURDATE(),CURDATE()+INTERVAL 1 YEAR);    

SELECT u.user_id, u.username, u.email, sp.plan_type, sp.start_date, sp.end_date
FROM Users u
JOIN Subscription_premium_features sp ON u.user_id = sp.user_id
WHERE CURDATE() BETWEEN sp.start_date AND sp.end_date;

-- task13:Identify users who logged more than 5 workout sessions in the last 7 days.
INSERT INTO Workout_logs (log_id, user_id, workout_date, total_duration, total_calories_burned,notes)
VALUES 
(35, 1, CURDATE() - INTERVAL 1 DAY, 45, 300,'Strength training'),
(36, 3, CURDATE() - INTERVAL 2 DAY, 30, 250,'Swimming'),
(37, 1, CURDATE() - INTERVAL 3 DAY, 60, 400,'Weight training'),
(38, 4, CURDATE() - INTERVAL 4 DAY, 50, 350,'Quick cardio'),
(39, 1, CURDATE() - INTERVAL 5 DAY, 40, 280,'Swimming'),
(40, 8, CURDATE() - INTERVAL 6 DAY, 35, 260,'Weight training'),
(41, 8, CURDATE() - INTERVAL 7 DAY, 55, 360,'Strength training');

SELECT u.user_id, u.username, COUNT(w.log_id) AS workout_count
FROM Users u
JOIN Workout_logs w ON u.user_id = 1
WHERE w.workout_date >= CURDATE() - INTERVAL 7 DAY
GROUP BY u.user_id, u.username
HAVING COUNT(w.log_id) > 5;

-- task14:Find users who have participated in at least three fitness challenges.

SELECT uc.user_id, u.username, COUNT(uc.challenge_id) AS challenge_count
FROM User_Challenges uc
JOIN Users u ON uc.user_id = u.user_id
GROUP BY uc.user_id, u.username
HAVING COUNT(uc.challenge_id) >= 3;

-- task15:Retrieve the top 10 users with the highest calorie burn this month.
SELECT 
    u.user_id,
    u.username,
    COALESCE(w.total_workout_calories, 0) + COALESCE(d.total_activity_calories, 0) AS total_calories_burned
FROM Users u
LEFT JOIN (
    SELECT user_id, SUM(total_calories_burned) AS total_workout_calories
    FROM Workout_logs
    WHERE MONTH(workout_date) = MONTH(CURDATE()) AND YEAR(workout_date) = YEAR(CURDATE())
    GROUP BY user_id
) w ON u.user_id = w.user_id
LEFT JOIN (
    SELECT user_id, SUM(total_calories_burned) AS total_activity_calories
    FROM Daily_activities
    WHERE MONTH(activity_date) = MONTH(CURDATE()) AND YEAR(activity_date) = YEAR(CURDATE())
    GROUP BY user_id
) d ON u.user_id = d.user_id
ORDER BY total_calories_burned DESC
LIMIT 10;

UPDATE daily_activities
SET total_calories_burned=5000
WHERE user_id=1;

UPDATE daily_activities
SET total_calories_burned=5000
WHERE user_id=11;

-- task16:Find users who log food intake daily but have not logged any physical activity.
INSERT INTO Nutritional_tracking 
(user_id, entry_date, meal_type, food_item, calories, protein_g, carbs_g, fats_g) 
VALUES
(1, CURDATE() - INTERVAL 1 DAY, 'Breakfast', 'Oatmeal', 250, 8, 45, 5),
(4, CURDATE() - INTERVAL 1 DAY, 'Lunch', 'Grilled Chicken Salad', 400, 35, 20, 15),
(5, CURDATE() - INTERVAL 2 DAY, 'Dinner', 'Brown Rice & Veggies', 500, 15, 60, 10),
(15, CURDATE() - INTERVAL 3 DAY, 'Breakfast', 'Smoothie', 300, 10, 40, 8),
(20, CURDATE() - INTERVAL 4 DAY, 'Lunch', 'Paneer Wrap', 450, 25, 35, 20),
(33, CURDATE() - INTERVAL 2 DAY, 'Dinner', 'Dal & Quinoa', 480, 20, 50, 12);

SELECT user_id, COUNT(DISTINCT entry_date) AS days_logged
FROM Nutritional_tracking
GROUP BY user_id;


SELECT u.user_id, u.username
FROM Users u
WHERE NOT EXISTS (
    SELECT 1 FROM Workout_logs w WHERE w.user_id = u.user_id
)
AND NOT EXISTS (
    SELECT 1 FROM Daily_activities d WHERE d.user_id = u.user_id
)
AND EXISTS (
    SELECT 1 FROM Nutritional_tracking n WHERE n.user_id = u.user_id
);
-- task 17:Ensure that when a user reaches their step goal, a badge is awarded automaticaly.

CREATE TABLE Badges (
  badge_id INT PRIMARY KEY AUTO_INCREMENT,
  user_id INT,
  badge_name VARCHAR(100),
  awarded_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (user_id) REFERENCES Users(user_id)
);

DELIMITER //
CREATE TRIGGER award_step_goal_badge
AFTER INSERT ON Daily_activities
FOR EACH ROW
BEGIN
  DECLARE goal DECIMAL(5,2);
  -- Get the user's step goal
  SELECT goal_target INTO goal FROM Users WHERE user_id = NEW.user_id;
  -- If today's steps meet or exceed the goal, award badge
  IF NEW.total_steps >= goal THEN
    INSERT INTO Badges (user_id, badge_name)
    VALUES (NEW.user_id, 'Step Goal Achiever');
  END IF;
END;
//
DELIMITER ;
drop trigger award_step_goal_badge;
INSERT INTO daily_activities (user_id, activity_date, total_steps, avg_heart_rate) 
VALUES (12, CURDATE()-INTERVAL 7 DAY, 30000,190);

SELECT * FROM Badges
WHERE user_id = 12;


-- TASK 18: Prevent users from logging negative or unrealistic step counts (e.g., -5000 steps).
DELIMITER //
CREATE TRIGGER validate_step_count
BEFORE INSERT ON Daily_activities
FOR EACH ROW
BEGIN
    IF NEW.total_steps < 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Step count cannot be negative';
    END IF;
    
    IF NEW.total_steps > 100000 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Step count exceeds realistic maximum (100,000)';
    END IF;
END //
DELIMITER ;

drop trigger validate_step_count;

-- This should fail with an error message
INSERT INTO Daily_activities (user_id, activity_date, total_steps, total_calories_burned, sleep_duration, avg_heart_rate)
VALUES (4, '2024-01-20', -5000, 2000, 7.5, 72);
-- o/p:step count cannot be negative

-- This should fail with an error message
INSERT INTO Daily_activities (user_id, activity_date, total_steps, total_calories_burned, sleep_duration, avg_heart_rate)
VALUES (4, '2024-01-20', 150000, 5000, 7.5, 72);
-- o/p:step count exceeds realastic maxiumum(100000)

-- This should succeed
INSERT INTO Daily_activities (user_id, activity_date, total_steps, total_calories_burned, sleep_duration, avg_heart_rate)
VALUES (4, '2024-01-20', 8500, 2200, 7.5, 72);

-- Verify the insertion worked
SELECT * FROM Daily_activities WHERE user_id = 4 AND activity_date = '2024-01-20';

-- This should succeed (right at the limit)
INSERT INTO Daily_activities (user_id, activity_date, total_steps, total_calories_burned, sleep_duration, avg_heart_rate)
VALUES (3, '2024-01-20', 100000, 6000, 7.5, 72);

-- Verify the insertion worked
SELECT * FROM Daily_activities WHERE user_id = 2 AND activity_date = '2024-01-20';

use fitness_tracker;

-- TASK 19: Ensure that when a premium subscription expires, access to advanced analytics is revoked.
ALTER TABLE subscription_premium_features
ADD COLUMN is_active BOOLEAN DEFAULT TRUE;
select * from subscription_premium_features;
SET GLOBAL event_scheduler = ON;
DELIMITER $$
CREATE EVENT revoke_advanced_analytics
ON SCHEDULE EVERY 1 DAY
STARTS CURRENT_TIMESTAMP
DO
BEGIN
  -- Mark expired subscriptions as inactive
  UPDATE subscription_premium_features
  SET is_active = FALSE
  WHERE end_date < CURDATE()
    AND auto_renew = FALSE
    AND is_active = TRUE;
END$$
DELIMITER ;
drop event revoke_advanced_analytics;

SET foreign_key_checks = 0;
INSERT INTO Subscription_premium_features (user_id, plan_type, start_date, end_date) VALUES
(14, 'Annual', CURDATE(),CURDATE()+INTERVAL 1 YEAR );
SHOW VARIABLES LIKE 'event_scheduler';
SHOW EVENTS LIKE 'revoke_advanced_analytics';
SHOW EVENTS;
use fitness_tracker;

-- TASK 20 : Update user progress charts immediately when a new workout log is added.
CREATE TABLE progress_chart (
  user_id int auto_increment,
  total_duration INT DEFAULT 0,         -- Total minutes of workouts
  total_calories INT DEFAULT 0,         -- Total calories burned
  workout_count INT DEFAULT 0,          -- Number of workouts logged
  last_updated DATE DEFAULT NULL,       -- Last workout date
   PRIMARY KEY (user_id),
  FOREIGN KEY (user_id) REFERENCES users(user_id)

ON DELETE CASCADE
    ON UPDATE CASCADE
);

DELIMITER $$
CREATE TRIGGER update_progress_chart
AFTER INSERT ON workout_logs
FOR EACH ROW
BEGIN
  -- Update existing progress chart
  UPDATE progress_chart
  SET 
    total_duration = total_duration + NEW.total_duration,
    total_calories = total_calories + NEW.total_calories_burned,
    workout_count = workout_count + 1,
    last_updated = NEW.workout_date
  WHERE user_id = NEW.user_id;

  -- Insert new chart if none exists
  INSERT INTO progress_chart (user_id, total_duration, total_calories, workout_count, last_updated)
  SELECT NEW.user_id, NEW.total_duration, NEW.total_calories_burned, 1, NEW.workout_date
  FROM DUAL
  WHERE NOT EXISTS (
    SELECT 1 FROM progress_chart WHERE user_id = NEW.user_id
  );
END$$

DELIMITER ;
SET foreign_key_checks = 0;
select * from progress_chart;

INSERT INTO Workout_logs (user_id, workout_date, total_duration, total_calories_burned, notes) VALUES
(100, '2025-09-11', 60, 450, 'Morning workout');
show columns from workout_logs;
select * from workout_logs;

-- task21:Identify users who have sudden spikes in heart rate and trigger a health alert.

-- Find users with heart rate spikes (>180 bpm)
SELECT u.user_id, u.username, d.activity_date, d.avg_heart_rate
FROM users u
JOIN daily_activities d ON u.user_id = d.user_id
WHERE d.avg_heart_rate > 180
ORDER BY d.activity_date DESC;

DELIMITER $$
-- Trigger to insert alert if HR > 180
CREATE TRIGGER trg_heart_rate_alert
AFTER INSERT ON daily_activities
FOR EACH ROW
BEGIN
    IF NEW.avg_heart_rate > 180 THEN
        INSERT INTO emergency_alerts (user_id, metric_type, metric_value, resolved)
        VALUES (NEW.user_id, 'Heart Rate', NEW.avg_heart_rate, FALSE);
    END IF;
END$$

DELIMITER ;

-- Insert test activity with HR spike
INSERT INTO daily_activities 
(user_id, activity_date, total_steps, total_calories_burned, sleep_duration, avg_heart_rate)
VALUES (2, CURDATE(), 8000, 2000, 7.0, 190);

-- Check alerts
SELECT * FROM emergency_alerts WHERE metric_type = 'Heart Rate';


DELIMITER $$

CREATE TRIGGER trg_assign_default_plan
AFTER INSERT ON users
FOR EACH ROW
BEGIN
    -- Assign default plan based on user's goal_target
    IF NEW.goal_target = 'Weight Loss' THEN
        INSERT INTO fitness_plans (user_id, plan_name, description)
        VALUES (NEW.user_id, 'Weight Loss Plan', 'Basic cardio + diet plan');
    ELSEIF NEW.goal_target = 'Muscle Gain' THEN
        INSERT INTO fitness_plans (user_id, plan_name, description)
        VALUES (NEW.user_id, 'Muscle Gain Plan', 'Strength training + protein diet');
    ELSE
        INSERT INTO fitness_plans (user_id, plan_name, description)
        VALUES (NEW.user_id, 'General Fitness Plan', 'Balanced workouts + lifestyle tips');
    END IF;
END$$

DELIMITER ;

-- Add new users

INSERT INTO Users  
(username, email, password_hash, date_of_birth, height, initial_weight, fitness_goal, goal_target, is_premium)  
VALUES  
('kiran', 'kiran@email.com', 'hash16', '1990-09-30', 175, 85, 'Muscle Gain', 70, TRUE);
drop trigger trg_assign_default_plan;

-- Check if default plans are assigned
SELECT u.username, u.goal_target, f.plan_name, f.description
FROM users u
JOIN fitness_plans f ON u.user_id = f.user_id;

-- task22:Ensure that when a new user joins, a default fitness plan is assigned based on their goals.

DELIMITER //

CREATE TRIGGER trg_assign_default_plan
AFTER INSERT ON users
FOR EACH ROW
BEGIN
    DECLARE plan_id INT;

    -- Find a matching template based on the user's fitness_goal
    SELECT id INTO plan_id
    FROM fitness_plan_templates
    WHERE LOWER(goal) = LOWER(NEW.fitness_goal)
    LIMIT 1;

    -- If no specific match found, assign general fitness
    IF plan_id IS NULL THEN
        SELECT id INTO plan_id
        FROM fitness_plan_templates
        WHERE goal = 'general_fitness'
        LIMIT 1;
    END IF;

    -- Insert mapping into user_fitness_plan
    INSERT INTO user_fitness_plan (user_id, id, assigned_date)
    VALUES (NEW.user_id, plan_id, CURDATE());
END;
//
DELIMITER ;

-- Insert new user
INSERT INTO users 
(username, email, password_hash, date_of_birth, height, initial_weight, fitness_goal, goal_target, is_premium, BMI) 
VALUES 
('Ravi', 'ravi@email.com', 'hash123', '1990-05-15', 175.00, 80.00, 'weight_loss', 70.00, TRUE, NULL);

-- Check assigned plan
SELECT * FROM user_fitness_plan;

-- TASK 23 : Send a reminder notification when a user hasn't logged any activity for three days.

CREATE TABLE notifications (
  id INT AUTO_INCREMENT PRIMARY KEY,
  user_id INT,
  message TEXT,
  sent_at DATETIME,
  FOREIGN KEY (user_id) REFERENCES users(user_id)
);

DELIMITER $$
CREATE EVENT send_inactivity_reminders
ON SCHEDULE EVERY 1 DAY
STARTS CURRENT_TIMESTAMP
DO
BEGIN
  INSERT INTO notifications (user_id, message, sent_at)
  SELECT u.user_id,
         CONCAT('Hi ', u.username, '! You haven’t logged any activity in 3 days. Let’s get moving!'),
         NOW()
  FROM users u
  WHERE NOT EXISTS (
    SELECT 1 FROM workout_logs wl
    WHERE wl.user_id = u.user_id
      AND wl.workout_date >= CURDATE() - INTERVAL 3 DAY
  );
END$$

DELIMITER ;

show events;
SELECT * FROM notifications WHERE sent_at >= CURDATE() - INTERVAL 1 DAY;

-- task24:Automatically suggest hydration reminders based on daily activity levels.
CREATE TABLE hydration_reminders (
    reminder_id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT,
    activity_date DATE,
    suggested_intake VARCHAR(100), -- e.g., "Drink 3L water"
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES users(user_id)
);

DELIMITER //

CREATE TRIGGER trg_suggest_hydration
AFTER INSERT ON daily_activities
FOR EACH ROW
BEGIN
    DECLARE intake_msg VARCHAR(100);

    -- Decide hydration recommendation
    IF NEW.total_steps < 5000 THEN
        SET intake_msg = 'Drink at least 2L of water today';
    ELSEIF NEW.total_steps BETWEEN 5000 AND 10000 THEN
        SET intake_msg = 'Drink at least 3L of water today';
    ELSE
        SET intake_msg = 'Drink at least 4L of water today';
    END IF;

    -- Insert into hydration_reminders table
    INSERT INTO hydration_reminders (user_id, activity_date, suggested_intake)
    VALUES (NEW.user_id, NEW.activity_date, intake_msg);
END;
//

DELIMITER ;

INSERT INTO daily_activities (user_id, activity_date, total_steps, total_calories_burned, sleep_duration, avg_heart_rate)
VALUES (7, '2025-09-10', 4000, 800, 7, 72);
-- output display in the hydration_remainder
SELECT * FROM hydration_reminders;

-- TASK : 25 : Generate a monthly report summarizing total steps, calories burned, and workout patterns for each user.
SELECT 
    u.user_id,
    u.username,
    
    -- Total steps and calories from daily activities
    COALESCE(SUM(da.total_steps), 0) AS total_steps,
    COALESCE(SUM(da.total_calories_burned), 0) AS total_daily_calories,
    
    -- Total calories from workouts
    COALESCE(SUM(wl.total_calories_burned), 0) AS total_workout_calories,
    
    -- Workout frequency and average duration
    COUNT(DISTINCT wl.workout_date) AS workout_days,
    ROUND(AVG(wl.total_duration), 1) AS avg_workout_duration
    
FROM 
    users u

    LEFT JOIN daily_activities da 
        ON u.user_id = da.user_id 
        AND MONTH(da.activity_date) = MONTH(CURRENT_DATE)
        AND YEAR(da.activity_date) = YEAR(CURRENT_DATE)

    LEFT JOIN workout_logs wl 
        ON u.user_id = wl.user_id 
        AND MONTH(wl.workout_date) = MONTH(CURRENT_DATE)
        AND YEAR(wl.workout_date) = YEAR(CURRENT_DATE)

GROUP BY 
    u.user_id, u.username
ORDER BY 
    total_steps DESC;




