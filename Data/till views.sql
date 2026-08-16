create schema shadownet;
CREATE TABLE shadownet.firewall_logs_stg (
    event_id VARCHAR(50),
    source_ip VARCHAR(50),
    destination_ip VARCHAR(50),
    port_number INT,
    attack_type VARCHAR(100),
    threat_level VARCHAR(50),
    country VARCHAR(100),
    protocol VARCHAR(20),
    action_taken VARCHAR(100),
    event_timestamp TIMESTAMP
);
SELECT COUNT(*) FROM shadownet.firewall_logs_stg;

CREATE TABLE shadownet.login_activity_logs_stg (
    login_id VARCHAR(50),
    user_id VARCHAR(50),
    login_location VARCHAR(100),
    device_type VARCHAR(100),
    browser VARCHAR(100),
    failed_attempts INT,
    login_status VARCHAR(50),
    mfa_status VARCHAR(50),
    login_timestamp TIMESTAMP
);
SELECT COUNT(*)
FROM shadownet.login_activity_logs_stg;

CREATE TABLE shadownet.api_security_logs_stg (
    api_request_id VARCHAR(50),
    endpoint VARCHAR(255),
    response_code INT,
    request_size INT,
    response_time NUMERIC,
    ip_address VARCHAR(50),
    attack_flag VARCHAR(20),
    api_timestamp TIMESTAMP
);
SELECT COUNT(*)
FROM shadownet.api_security_logs_stg;

CREATE TABLE shadownet.malware_detection_events_stg (
    malware_event_id VARCHAR(50),
    device_id VARCHAR(50),
    malware_type VARCHAR(100),
    severity_level VARCHAR(50),
    detection_time TIMESTAMP,
    isolation_status VARCHAR(50),
    resolution_status VARCHAR(50)
);
SELECT COUNT(*)
FROM shadownet.malware_detection_events_stg;

CREATE TABLE shadownet.dark_web_monitoring_data_stg (
    threat_id VARCHAR(50),
    keyword_detected VARCHAR(255),
    source_channel VARCHAR(100),
    risk_score NUMERIC,
    threat_category VARCHAR(100),
    mention_count INT,
    detection_timestamp TIMESTAMP
);
SELECT COUNT(*)
FROM shadownet.dark_web_monitoring_data_stg;

CREATE TABLE shadownet.cloud_infrastructure_events_stg (
    event_id VARCHAR(50),
    vm_id VARCHAR(50),
    cpu_usage NUMERIC,
    memory_usage NUMERIC,
    unauthorized_access_flag BOOLEAN,
    service_status VARCHAR(50),
    region VARCHAR(100),
    cloud_timestamp TIMESTAMP
);
SELECT COUNT(*)
FROM shadownet.cloud_infrastructure_events_stg;

CREATE TABLE shadownet.email_phishing_logs_stg (
    email_id VARCHAR(50),
    sender_domain VARCHAR(255),
    target_user VARCHAR(100),
    spam_score NUMERIC,
    phishing_flag BOOLEAN,
    attachment_type VARCHAR(100),
    email_status VARCHAR(50),
    email_timestamp TIMESTAMP
);
SELECT COUNT(*)
FROM shadownet.email_phishing_logs_stg;

SELECT
COUNT(*) FILTER (WHERE event_id IS NULL) AS null_event_id,
COUNT(*) FILTER (WHERE source_ip IS NULL) AS null_source_ip,
COUNT(*) FILTER (WHERE destination_ip IS NULL) AS null_destination_ip,
COUNT(*) FILTER (WHERE event_timestamp IS NULL) AS null_timestamp
FROM shadownet.firewall_logs_stg;

-- Warehouse Design
CREATE TABLE shadownet.dim_time (
    time_key SERIAL PRIMARY KEY,
    full_timestamp TIMESTAMP,
    date_value DATE,
    year INT,
    quarter INT,
    month INT,
    day INT,
    hour INT
);
SELECT table_name
FROM information_schema.tables
WHERE table_schema = 'shadownet'
ORDER BY table_name;

CREATE TABLE shadownet.dim_location (
    location_key SERIAL PRIMARY KEY,
    location_name VARCHAR(100) UNIQUE
);
CREATE TABLE shadownet.dim_user (
    user_key SERIAL PRIMARY KEY,
    user_id VARCHAR(50) UNIQUE
);
CREATE TABLE shadownet.dim_device (
    device_key SERIAL PRIMARY KEY,
    device_id VARCHAR(50),
    device_type VARCHAR(100)
);
CREATE TABLE shadownet.dim_threat (
    threat_key SERIAL PRIMARY KEY,
    threat_name VARCHAR(100) UNIQUE
);
CREATE TABLE shadownet.dim_attack_type (
    attack_type_key SERIAL PRIMARY KEY,
    attack_type_name VARCHAR(100) UNIQUE
);
INSERT INTO shadownet.dim_location(location_name)
SELECT DISTINCT country
FROM shadownet.firewall_logs_stg
WHERE country IS NOT NULL
ON CONFLICT (location_name) DO NOTHING;

SELECT COUNT(*)
FROM shadownet.dim_location;
INSERT INTO shadownet.dim_user(user_id)
SELECT DISTINCT user_id
FROM shadownet.login_activity_logs_stg
WHERE user_id IS NOT NULL
ON CONFLICT (user_id) DO NOTHING;
INSERT INTO shadownet.dim_device(device_id, device_type)
SELECT DISTINCT
    device_id,
    device_type
FROM shadownet.malware_detection_events_stg
WHERE device_id IS NOT NULL;
SELECT column_name
FROM information_schema.columns
WHERE table_schema='shadownet'
AND table_name='dim_device';

INSERT INTO shadownet.dim_device(device_id, device_type)
SELECT DISTINCT
    device_id,
    'Unknown'
FROM shadownet.malware_detection_events_stg
WHERE device_id IS NOT NULL;
SELECT COUNT(*)
FROM shadownet.dim_device;
INSERT INTO shadownet.dim_threat(threat_name)
SELECT DISTINCT threat_category
FROM shadownet.dark_web_monitoring_data_stg
WHERE threat_category IS NOT NULL
ON CONFLICT (threat_name) DO NOTHING;
SELECT COUNT(*)
FROM shadownet.dim_threat;

INSERT INTO shadownet.dim_attack_type(attack_type_name)
SELECT DISTINCT attack_type
FROM shadownet.firewall_logs_stg
WHERE attack_type IS NOT NULL
ON CONFLICT (attack_type_name) DO NOTHING;
SELECT COUNT(*)
FROM shadownet.dim_attack_type;

CREATE TABLE shadownet.fact_firewall_events (
    firewall_key SERIAL PRIMARY KEY,
    event_id VARCHAR(50),
    source_ip VARCHAR(50),
    destination_ip VARCHAR(50),
    port_number INT,
    threat_level VARCHAR(50),
    protocol VARCHAR(20),
    action_taken VARCHAR(100),
    event_timestamp TIMESTAMP,
    location_key INT,
    attack_type_key INT
);
ALTER TABLE shadownet.fact_firewall_events
ADD CONSTRAINT fk_firewall_location
FOREIGN KEY (location_key)
REFERENCES shadownet.dim_location(location_key);
ALTER TABLE shadownet.fact_firewall_events
ADD CONSTRAINT fk_firewall_attack
FOREIGN KEY (attack_type_key)
REFERENCES shadownet.dim_attack_type(attack_type_key);

INSERT INTO shadownet.fact_firewall_events (
    event_id,
    source_ip,
    destination_ip,
    port_number,
    threat_level,
    protocol,
    action_taken,
    event_timestamp,
    location_key,
    attack_type_key
)
SELECT
    f.event_id,
    f.source_ip,
    f.destination_ip,
    f.port_number,
    f.threat_level,
    f.protocol,
    f.action_taken,
    f.event_timestamp,
    dl.location_key,
    da.attack_type_key
FROM shadownet.firewall_logs_stg f
LEFT JOIN shadownet.dim_location dl
    ON f.country = dl.location_name
LEFT JOIN shadownet.dim_attack_type da
    ON f.attack_type = da.attack_type_name;
SELECT COUNT(*)
FROM shadownet.fact_firewall_events;

CREATE TABLE shadownet.fact_login_events (
    login_key SERIAL PRIMARY KEY,
    login_id VARCHAR(50),
    failed_attempts INT,
    login_status VARCHAR(50),
    mfa_status VARCHAR(50),
    login_timestamp TIMESTAMP,
    user_key INT,
    location_key INT
);
ALTER TABLE shadownet.fact_login_events
ADD CONSTRAINT fk_login_user
FOREIGN KEY (user_key)
REFERENCES shadownet.dim_user(user_key);
ALTER TABLE shadownet.fact_login_events
ADD CONSTRAINT fk_login_location
FOREIGN KEY (location_key)
REFERENCES shadownet.dim_location(location_key);

INSERT INTO shadownet.dim_user(user_id)
SELECT DISTINCT user_id
FROM shadownet.login_activity_logs_stg
WHERE user_id IS NOT NULL
ON CONFLICT (user_id) DO NOTHING;
SELECT COUNT(*)
FROM shadownet.dim_user;

INSERT INTO shadownet.fact_login_events (
    login_id,
    failed_attempts,
    login_status,
    mfa_status,
    login_timestamp,
    user_key,
    location_key
)
SELECT
    l.login_id,
    l.failed_attempts,
    l.login_status,
    l.mfa_status,
    l.login_timestamp,
    du.user_key,
    dl.location_key
FROM shadownet.login_activity_logs_stg l
LEFT JOIN shadownet.dim_user du
    ON l.user_id = du.user_id
LEFT JOIN shadownet.dim_location dl
    ON l.login_location = dl.location_name;
	SELECT COUNT(*)
FROM shadownet.fact_login_events;

CREATE TABLE shadownet.fact_api_events (
    api_key SERIAL PRIMARY KEY,
    api_request_id VARCHAR(50),
    endpoint VARCHAR(255),
    response_code INT,
    request_size INT,
    response_time NUMERIC,
    ip_address VARCHAR(50),
    attack_flag VARCHAR(20),
    api_timestamp TIMESTAMP
);
INSERT INTO shadownet.fact_api_events (
    api_request_id,
    endpoint,
    response_code,
    request_size,
    response_time,
    ip_address,
    attack_flag,
    api_timestamp
)
SELECT
    api_request_id,
    endpoint,
    response_code,
    request_size,
    response_time,
    ip_address,
    attack_flag,
    api_timestamp
FROM shadownet.api_security_logs_stg;
SELECT COUNT(*)
FROM shadownet.fact_api_events;
CREATE TABLE shadownet.fact_malware_events (
    malware_key SERIAL PRIMARY KEY,
    malware_event_id VARCHAR(50),
    malware_type VARCHAR(100),
    severity_level VARCHAR(50),
    detection_time TIMESTAMP,
    isolation_status VARCHAR(50),
    resolution_status VARCHAR(50),
    device_key INT
);
INSERT INTO shadownet.fact_malware_events (
    malware_event_id,
    malware_type,
    severity_level,
    detection_time,
    isolation_status,
    resolution_status,
    device_key
)
SELECT
    m.malware_event_id,
    m.malware_type,
    m.severity_level,
    m.detection_time,
    m.isolation_status,
    m.resolution_status,
    d.device_key
FROM shadownet.malware_detection_events_stg m
LEFT JOIN shadownet.dim_device d
    ON m.device_id = d.device_id;
	CREATE TABLE shadownet.fact_darkweb_events (
    darkweb_key SERIAL PRIMARY KEY,
    threat_id VARCHAR(50),
    keyword_detected VARCHAR(255),
    source_channel VARCHAR(100),
    risk_score NUMERIC,
    mention_count INT,
    detection_timestamp TIMESTAMP,
    threat_key INT
);
INSERT INTO shadownet.fact_darkweb_events (
    threat_id,
    keyword_detected,
    source_channel,
    risk_score,
    mention_count,
    detection_timestamp,
    threat_key
)
SELECT
    d.threat_id,
    d.keyword_detected,
    d.source_channel,
    d.risk_score,
    d.mention_count,
    d.detection_timestamp,
    t.threat_key
FROM shadownet.dark_web_monitoring_data_stg d
LEFT JOIN shadownet.dim_threat t
    ON d.threat_category = t.threat_name;
CREATE TABLE shadownet.fact_cloud_events (
    cloud_key SERIAL PRIMARY KEY,
    event_id VARCHAR(50),
    vm_id VARCHAR(50),
    cpu_usage NUMERIC,
    memory_usage NUMERIC,
    unauthorized_access_flag BOOLEAN,
    service_status VARCHAR(50),
    cloud_timestamp TIMESTAMP,
    location_key INT
);
INSERT INTO shadownet.fact_cloud_events (
    event_id,
    vm_id,
    cpu_usage,
    memory_usage,
    unauthorized_access_flag,
    service_status,
    cloud_timestamp,
    location_key
)
SELECT
    c.event_id,
    c.vm_id,
    c.cpu_usage,
    c.memory_usage,
    c.unauthorized_access_flag,
    c.service_status,
    c.cloud_timestamp,
    l.location_key
FROM shadownet.cloud_infrastructure_events_stg c
LEFT JOIN shadownet.dim_location l
    ON c.region = l.location_name;
CREATE TABLE shadownet.fact_email_threats (
    email_key SERIAL PRIMARY KEY,
    email_id VARCHAR(50),
    sender_domain VARCHAR(255),
    spam_score NUMERIC,
    phishing_flag BOOLEAN,
    attachment_type VARCHAR(100),
    email_status VARCHAR(50),
    email_timestamp TIMESTAMP,
    user_key INT
);
INSERT INTO shadownet.fact_email_threats (
    email_id,
    sender_domain,
    spam_score,
    phishing_flag,
    attachment_type,
    email_status,
    email_timestamp,
    user_key
)
SELECT
    e.email_id,
    e.sender_domain,
    e.spam_score,
    e.phishing_flag,
    e.attachment_type,
    e.email_status,
    e.email_timestamp,
    u.user_key
FROM shadownet.email_phishing_logs_stg e
LEFT JOIN shadownet.dim_user u
    ON e.target_user = u.user_id;

-- views
-- Threat Intelligence View
CREATE OR REPLACE VIEW shadownet.vw_threat_intelligence AS
SELECT
    f.attack_type_key,
    a.attack_type_name,
    l.location_name AS country,
    COUNT(*) AS attack_count
FROM shadownet.fact_firewall_events f
LEFT JOIN shadownet.dim_attack_type a
    ON f.attack_type_key = a.attack_type_key
LEFT JOIN shadownet.dim_location l
    ON f.location_key = l.location_key
GROUP BY
    f.attack_type_key,
    a.attack_type_name,
    l.location_name;
	SELECT *
FROM shadownet.vw_threat_intelligence
LIMIT 10;
--Create User Risk View
CREATE OR REPLACE VIEW shadownet.vw_user_risk AS
SELECT
    u.user_id,
    COUNT(*) AS total_logins,
    SUM(failed_attempts) AS total_failed_attempts,
    COUNT(CASE WHEN mfa_status = 'Disabled' THEN 1 END) AS mfa_disabled_count
FROM shadownet.fact_login_events fl
JOIN shadownet.dim_user u
    ON fl.user_key = u.user_key
GROUP BY u.user_id;
-- API Attack View
CREATE OR REPLACE VIEW shadownet.vw_api_attack AS
SELECT
    endpoint,
    COUNT(*) AS total_requests,
    AVG(response_time) AS avg_response_time,
    SUM(CASE WHEN attack_flag = 'Yes' THEN 1 ELSE 0 END) AS attack_requests
FROM shadownet.fact_api_events
GROUP BY endpoint;
-- Create Malware Intelligence View
CREATE OR REPLACE VIEW shadownet.vw_malware_intelligence AS
SELECT
    malware_type,
    severity_level,
    COUNT(*) AS infection_count
FROM shadownet.fact_malware_events
GROUP BY malware_type, severity_level;
--Create Cloud Security View
CREATE OR REPLACE VIEW shadownet.vw_cloud_security AS
SELECT
    service_status,
    COUNT(*) AS total_events,
    AVG(cpu_usage) AS avg_cpu_usage,
    SUM(CASE
            WHEN unauthorized_access_flag = TRUE
            THEN 1
            ELSE 0
        END) AS unauthorized_access_count
FROM shadownet.fact_cloud_events
GROUP BY service_status;
--Daily Security Report Procedure
CREATE OR REPLACE PROCEDURE shadownet.sp_daily_security_report()
LANGUAGE plpgsql
AS $$
DECLARE
    total_attacks INT;
    total_logins INT;
    total_api_requests INT;
BEGIN

    SELECT COUNT(*)
    INTO total_attacks
    FROM shadownet.fact_firewall_events;

    SELECT COUNT(*)
    INTO total_logins
    FROM shadownet.fact_login_events;

    SELECT COUNT(*)
    INTO total_api_requests
    FROM shadownet.fact_api_events;

    RAISE NOTICE 'Total Attacks: %', total_attacks;
    RAISE NOTICE 'Total Logins: %', total_logins;
    RAISE NOTICE 'Total API Requests: %', total_api_requests;

END;
$$;
-- Create Threat Scoring Procedure
CREATE OR REPLACE PROCEDURE shadownet.sp_threat_scoring()
LANGUAGE plpgsql
AS $$
DECLARE
    total_attacks INT;
    total_malware INT;
    threat_score NUMERIC;
BEGIN

    SELECT COUNT(*)
    INTO total_attacks
    FROM shadownet.fact_firewall_events;

    SELECT COUNT(*)
    INTO total_malware
    FROM shadownet.fact_malware_events;

    threat_score := (total_attacks * 0.7) +
                    (total_malware * 0.3);

    RAISE NOTICE 'Global Threat Score: %', threat_score;

END;
$$;
SELECT routine_name
FROM information_schema.routines
WHERE routine_schema = 'shadownet';

CALL shadownet.sp_threat_scoring();
CREATE OR REPLACE PROCEDURE shadownet.sp_user_risk_score()
LANGUAGE plpgsql
AS $$
DECLARE
    high_risk_users INT;
BEGIN

    SELECT COUNT(*)
    INTO high_risk_users
    FROM shadownet.fact_login_events
    WHERE failed_attempts > 3;

    RAISE NOTICE 'High Risk Users: %', high_risk_users;

END;
$$;
CREATE OR REPLACE PROCEDURE shadownet.sp_security_health()
LANGUAGE plpgsql
AS $$
DECLARE
    firewall_score NUMERIC;
    login_score NUMERIC;
    health_score NUMERIC;
BEGIN

    firewall_score := 100;
    login_score := 100;

    health_score := (firewall_score + login_score) / 2;

    RAISE NOTICE 'Security Health Score: %', health_score;

END;
$$;
CREATE OR REPLACE PROCEDURE shadownet.sp_security_health()
LANGUAGE plpgsql
AS $$
DECLARE
    firewall_score NUMERIC;
    login_score NUMERIC;
    health_score NUMERIC;
BEGIN

    firewall_score := 100;
    login_score := 100;

    health_score := (firewall_score + login_score) / 2;

    RAISE NOTICE 'Security Health Score: %', health_score;

END;
$$;CREATE OR REPLACE PROCEDURE shadownet.sp_security_health()
LANGUAGE plpgsql
AS $$
DECLARE
    firewall_score NUMERIC;
    login_score NUMERIC;
    health_score NUMERIC;
BEGIN

    firewall_score := 100;
    login_score := 100;

    health_score := (firewall_score + login_score) / 2;

    RAISE NOTICE 'Security Health Score: %', health_score;

END;
$$;CREATE OR REPLACE PROCEDURE shadownet.sp_security_health()
LANGUAGE plpgsql
AS $$
DECLARE
    firewall_score NUMERIC;
    login_score NUMERIC;
    health_score NUMERIC;
BEGIN

    firewall_score := 100;
    login_score := 100;

    health_score := (firewall_score + login_score) / 2;

    RAISE NOTICE 'Security Health Score: %', health_score;

END;
$$;

CREATE OR REPLACE PROCEDURE shadownet.sp_incident_priority()
LANGUAGE plpgsql
AS $$
DECLARE
    critical_incidents INT;
BEGIN

    SELECT COUNT(*)
    INTO critical_incidents
    FROM shadownet.fact_malware_events
    WHERE severity_level = 'High';

    RAISE NOTICE 'Critical Incidents: %', critical_incidents;

END;
$$;

-- triggers
--Trigger 1: Brute Force Attack
CREATE TABLE shadownet.security_alerts (
    alert_id SERIAL PRIMARY KEY,
    alert_type VARCHAR(100),
    alert_message TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);
CREATE OR REPLACE FUNCTION shadownet.fn_brute_force_alert()
RETURNS TRIGGER AS $$
BEGIN
    IF NEW.failed_attempts > 5 THEN
        INSERT INTO shadownet.security_alerts(
            alert_type,
            alert_message
        )
        VALUES(
            'Brute Force Attack',
            'Failed attempts exceeded 5'
        );
    END IF;

    RETURN NEW;
END;
$$ LANGUAGE plpgsql;
CREATE TRIGGER trg_brute_force_attack
AFTER INSERT ON shadownet.fact_login_events
FOR EACH ROW
EXECUTE FUNCTION shadownet.fn_brute_force_alert();
INSERT INTO shadownet.fact_login_events(
login_id,
failed_attempts,
login_status,
mfa_status,
login_timestamp,
user_key,
location_key
)
VALUES(
'TEST001',
10,
'Failed',
'Disabled',
CURRENT_TIMESTAMP,
1,
1
);
SELECT * 
FROM shadownet.security_alerts;
--Trigger 2: Malware Detection Alert
CREATE OR REPLACE FUNCTION shadownet.fn_malware_alert()
RETURNS TRIGGER AS $$
BEGIN
    IF NEW.severity_level = 'High' THEN
        INSERT INTO shadownet.security_alerts(
            alert_type,
            alert_message
        )
        VALUES(
            'Malware Alert',
            'High Severity Malware Detected'
        );
    END IF;

    RETURN NEW;
END;
$$ LANGUAGE plpgsql;
CREATE TRIGGER trg_malware_alert
AFTER INSERT ON shadownet.fact_malware_events
FOR EACH ROW
EXECUTE FUNCTION shadownet.fn_malware_alert();
INSERT INTO shadownet.fact_malware_events(
malware_event_id,
malware_type,
severity_level,
detection_time,
isolation_status,
resolution_status,
device_key
)
VALUES(
'TEST001',
'Trojan',
'High',
CURRENT_TIMESTAMP,
'Yes',
'Open',
1
);
SELECT * FROM shadownet.security_alerts;
-- DDoS alerts
CREATE OR REPLACE FUNCTION shadownet.fn_ddos_alert()
RETURNS TRIGGER AS $$
BEGIN
    IF NEW.attack_flag = 'Yes' THEN
        INSERT INTO shadownet.security_alerts(
            alert_type,
            alert_message
        )
        VALUES(
            'DDoS Alert',
            'Potential API Attack Detected'
        );
    END IF;

    RETURN NEW;
END;
$$ LANGUAGE plpgsql;
CREATE TRIGGER trg_ddos_alert
AFTER INSERT ON shadownet.fact_api_events
FOR EACH ROW
EXECUTE FUNCTION shadownet.fn_ddos_alert();
INSERT INTO shadownet.fact_api_events(
api_request_id,
endpoint,
response_code,
request_size,
response_time,
ip_address,
attack_flag,
api_timestamp
)
VALUES(
'TEST001',
'/login',
500,
1000,
200,
'192.168.1.1',
'Yes',
CURRENT_TIMESTAMP
);
SELECT * FROM shadownet.security_alerts;

--Trigger 4: Unauthorized Access Alert
CREATE OR REPLACE FUNCTION shadownet.fn_unauthorized_access_alert()
RETURNS TRIGGER AS $$
BEGIN
    IF NEW.unauthorized_access_flag = TRUE THEN
        INSERT INTO shadownet.security_alerts(
            alert_type,
            alert_message
        )
        VALUES(
            'Cloud Security Alert',
            'Unauthorized Access Detected'
        );
    END IF;

    RETURN NEW;
END;
$$ LANGUAGE plpgsql;
CREATE TRIGGER trg_unauthorized_access
AFTER INSERT ON shadownet.fact_cloud_events
FOR EACH ROW
EXECUTE FUNCTION shadownet.fn_unauthorized_access_alert();
INSERT INTO shadownet.fact_cloud_events(
event_id,
vm_id,
cpu_usage,
memory_usage,
unauthorized_access_flag,
service_status,
cloud_timestamp,
location_key
)
VALUES(
'TEST001',
'VM001',
90,
80,
TRUE,
'Running',
CURRENT_TIMESTAMP,
1
);
SELECT * FROM shadownet.security_alerts;
--Trigger 5: Phishing Alert
CREATE OR REPLACE FUNCTION shadownet.fn_phishing_alert()
RETURNS TRIGGER AS $$
BEGIN
    IF NEW.spam_score > 90 THEN
        INSERT INTO shadownet.security_alerts(
            alert_type,
            alert_message
        )
        VALUES(
            'Phishing Alert',
            'High Spam Score Email Detected'
        );
    END IF;

    RETURN NEW;
END;
$$ LANGUAGE plpgsql;
CREATE TRIGGER trg_phishing_alert
AFTER INSERT ON shadownet.fact_email_threats
FOR EACH ROW
EXECUTE FUNCTION shadownet.fn_phishing_alert();
INSERT INTO shadownet.fact_email_threats(
email_id,
sender_domain,
spam_score,
phishing_flag,
attachment_type,
email_status,
email_timestamp,
user_key
)
VALUES(
'TEST001',
'fakebank.com',
95,
TRUE,
'pdf',
'Blocked',
CURRENT_TIMESTAMP,
1
);
SELECT * FROM shadownet.security_alerts;
-- materialized view
-- 1. Global Threat Summary
CREATE MATERIALIZED VIEW shadownet.mv_global_threat_summary AS
SELECT
    a.attack_type_name,
    COUNT(*) AS total_attacks
FROM shadownet.fact_firewall_events f
JOIN shadownet.dim_attack_type a
ON f.attack_type_key = a.attack_type_key
GROUP BY a.attack_type_name;

--2: User Security Summary
CREATE MATERIALIZED VIEW shadownet.mv_user_security_summary AS
SELECT
    u.user_id,
    COUNT(*) AS login_count,
    SUM(f.failed_attempts) AS total_failed_attempts
FROM shadownet.fact_login_events f
JOIN shadownet.dim_user u
ON f.user_key = u.user_key
GROUP BY u.user_id;
-- 3: API Security Summary
CREATE MATERIALIZED VIEW shadownet.mv_api_security_summary AS
SELECT
    endpoint,
    COUNT(*) AS total_requests,
    AVG(response_time) AS avg_response_time
FROM shadownet.fact_api_events
GROUP BY endpoint;
-- 4: Cloud Security Summary
CREATE MATERIALIZED VIEW shadownet.mv_cloud_security_summary AS
SELECT
    service_status,
    COUNT(*) AS total_events,
    AVG(cpu_usage) AS avg_cpu_usage,
    AVG(memory_usage) AS avg_memory_usage
FROM shadownet.fact_cloud_events
GROUP BY service_status;
--5: SOC Incident Summary
CREATE MATERIALIZED VIEW shadownet.mv_soc_incident_summary AS
SELECT
    alert_type,
    COUNT(*) AS total_alerts
FROM shadownet.security_alerts
GROUP BY alert_type;

SELECT * FROM shadownet.security_alerts LIMIT 5;

SELECT COUNT(*)
FROM shadownet.security_alerts;
SELECT *
FROM shadownet.security_alerts
ORDER BY created_at DESC
LIMIT 10;

select current_database();
SELECT *
FROM shadownet.security_alerts
ORDER BY created_at DESC
LIMIT 5;
SELECT table_name
FROM information_schema.tables
WHERE table_schema = 'public'
ORDER BY table_name;
SELECT COUNT(*) FROM public.firewall_logs_stg;
SELECT COUNT(*) FROM shadownet.fact_firewall_events;
;
SELECT MAX(firewall_key)
FROM shadownet.fact_firewall_events;
SELECT routine_name
FROM information_schema.routines
WHERE routine_schema='shadownet';
SELECT COUNT(*)
FROM shadownet.security_alerts;
SELECT matviewname
FROM pg_matviews
WHERE schemaname='shadownet';
SELECT trigger_name,
       event_object_table
FROM information_schema.triggers
WHERE trigger_schema = 'shadownet';