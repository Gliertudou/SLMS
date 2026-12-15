-- ============================================================
-- SLMS 数据库修改审计（触发器日志）
-- 作用：为 11 张基表各建 INSERT / UPDATE / DELETE 三个触发器，
--       任何来源（读者端、管理端、Navicat、脚本）的写操作都写入 db_change_log。
-- 操作人来源：应用在每个新连接上执行 SET @app_actor / @app_side；
--       未设置时（如直接执行 SQL）记为 system。
-- 执行：mysql -uroot -p < db/audit_trigger.sql   （可重复执行，幂等）
-- ============================================================
USE SLMS;

CREATE TABLE IF NOT EXISTS db_change_log (
    log_id      BIGINT UNSIGNED NOT NULL AUTO_INCREMENT COMMENT '日志ID',
    table_name  VARCHAR(64)  NOT NULL COMMENT '被修改的表名',
    operation   VARCHAR(10)  NOT NULL COMMENT 'INSERT / UPDATE / DELETE',
    row_pk      VARCHAR(64)  NOT NULL COMMENT '被修改记录的主键值',
    old_data    JSON         NULL     COMMENT '修改前整行（DELETE/UPDATE 有值）',
    new_data    JSON         NULL     COMMENT '修改后整行（INSERT/UPDATE 有值）',
    actor       VARCHAR(64)  NOT NULL DEFAULT 'system' COMMENT '操作者：reader:卡号 / admin:用户名 / system',
    actor_side  VARCHAR(10)  NOT NULL DEFAULT 'system' COMMENT '来源端：reader / admin / system',
    change_time DATETIME(3)  NOT NULL DEFAULT CURRENT_TIMESTAMP(3) COMMENT '发生时间',
    PRIMARY KEY (log_id),
    KEY idx_dcl_table (table_name, change_time),
    KEY idx_dcl_actor (actor, change_time),
    KEY idx_dcl_time  (change_time)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='数据库修改触发器审计日志';

-- ---------- reader ----------
DROP TRIGGER IF EXISTS trg_reader_ai;
CREATE TRIGGER trg_reader_ai AFTER INSERT ON reader FOR EACH ROW
INSERT INTO db_change_log (table_name, operation, row_pk, old_data, new_data, actor, actor_side)
VALUES ('reader', 'INSERT', CAST(NEW.reader_id AS CHAR), NULL,
        JSON_OBJECT('reader_id', NEW.reader_id, 'card_no', NEW.card_no, 'phone', NEW.phone, 'password', NEW.password, 'name', NEW.name, 'gender', NEW.gender, 'email', NEW.email, 'college', NEW.college, 'credit_score', NEW.credit_score, 'status', NEW.status, 'register_time', NEW.register_time, 'last_login_time', NEW.last_login_time),
        IFNULL(@app_actor, 'system'), IFNULL(@app_side, 'system'));

DROP TRIGGER IF EXISTS trg_reader_au;
CREATE TRIGGER trg_reader_au AFTER UPDATE ON reader FOR EACH ROW
INSERT INTO db_change_log (table_name, operation, row_pk, old_data, new_data, actor, actor_side)
VALUES ('reader', 'UPDATE', CAST(NEW.reader_id AS CHAR),
        JSON_OBJECT('reader_id', OLD.reader_id, 'card_no', OLD.card_no, 'phone', OLD.phone, 'password', OLD.password, 'name', OLD.name, 'gender', OLD.gender, 'email', OLD.email, 'college', OLD.college, 'credit_score', OLD.credit_score, 'status', OLD.status, 'register_time', OLD.register_time, 'last_login_time', OLD.last_login_time),
        JSON_OBJECT('reader_id', NEW.reader_id, 'card_no', NEW.card_no, 'phone', NEW.phone, 'password', NEW.password, 'name', NEW.name, 'gender', NEW.gender, 'email', NEW.email, 'college', NEW.college, 'credit_score', NEW.credit_score, 'status', NEW.status, 'register_time', NEW.register_time, 'last_login_time', NEW.last_login_time),
        IFNULL(@app_actor, 'system'), IFNULL(@app_side, 'system'));

DROP TRIGGER IF EXISTS trg_reader_ad;
CREATE TRIGGER trg_reader_ad AFTER DELETE ON reader FOR EACH ROW
INSERT INTO db_change_log (table_name, operation, row_pk, old_data, new_data, actor, actor_side)
VALUES ('reader', 'DELETE', CAST(OLD.reader_id AS CHAR),
        JSON_OBJECT('reader_id', OLD.reader_id, 'card_no', OLD.card_no, 'phone', OLD.phone, 'password', OLD.password, 'name', OLD.name, 'gender', OLD.gender, 'email', OLD.email, 'college', OLD.college, 'credit_score', OLD.credit_score, 'status', OLD.status, 'register_time', OLD.register_time, 'last_login_time', OLD.last_login_time),
        NULL,
        IFNULL(@app_actor, 'system'), IFNULL(@app_side, 'system'));

-- ---------- admin ----------
DROP TRIGGER IF EXISTS trg_admin_ai;
CREATE TRIGGER trg_admin_ai AFTER INSERT ON admin FOR EACH ROW
INSERT INTO db_change_log (table_name, operation, row_pk, old_data, new_data, actor, actor_side)
VALUES ('admin', 'INSERT', CAST(NEW.admin_id AS CHAR), NULL,
        JSON_OBJECT('admin_id', NEW.admin_id, 'username', NEW.username, 'password', NEW.password, 'real_name', NEW.real_name, 'role', NEW.role, 'status', NEW.status, 'create_time', NEW.create_time),
        IFNULL(@app_actor, 'system'), IFNULL(@app_side, 'system'));

DROP TRIGGER IF EXISTS trg_admin_au;
CREATE TRIGGER trg_admin_au AFTER UPDATE ON admin FOR EACH ROW
INSERT INTO db_change_log (table_name, operation, row_pk, old_data, new_data, actor, actor_side)
VALUES ('admin', 'UPDATE', CAST(NEW.admin_id AS CHAR),
        JSON_OBJECT('admin_id', OLD.admin_id, 'username', OLD.username, 'password', OLD.password, 'real_name', OLD.real_name, 'role', OLD.role, 'status', OLD.status, 'create_time', OLD.create_time),
        JSON_OBJECT('admin_id', NEW.admin_id, 'username', NEW.username, 'password', NEW.password, 'real_name', NEW.real_name, 'role', NEW.role, 'status', NEW.status, 'create_time', NEW.create_time),
        IFNULL(@app_actor, 'system'), IFNULL(@app_side, 'system'));

DROP TRIGGER IF EXISTS trg_admin_ad;
CREATE TRIGGER trg_admin_ad AFTER DELETE ON admin FOR EACH ROW
INSERT INTO db_change_log (table_name, operation, row_pk, old_data, new_data, actor, actor_side)
VALUES ('admin', 'DELETE', CAST(OLD.admin_id AS CHAR),
        JSON_OBJECT('admin_id', OLD.admin_id, 'username', OLD.username, 'password', OLD.password, 'real_name', OLD.real_name, 'role', OLD.role, 'status', OLD.status, 'create_time', OLD.create_time),
        NULL,
        IFNULL(@app_actor, 'system'), IFNULL(@app_side, 'system'));

-- ---------- book ----------
DROP TRIGGER IF EXISTS trg_book_ai;
CREATE TRIGGER trg_book_ai AFTER INSERT ON book FOR EACH ROW
INSERT INTO db_change_log (table_name, operation, row_pk, old_data, new_data, actor, actor_side)
VALUES ('book', 'INSERT', CAST(NEW.book_id AS CHAR), NULL,
        JSON_OBJECT('book_id', NEW.book_id, 'isbn', NEW.isbn, 'title', NEW.title, 'author', NEW.author, 'publisher', NEW.publisher, 'category', NEW.category, 'publish_date', NEW.publish_date, 'total_copies', NEW.total_copies, 'borrowed_count', NEW.borrowed_count, 'available_count', NEW.available_count, 'cover', NEW.cover, 'status', NEW.status, 'create_time', NEW.create_time),
        IFNULL(@app_actor, 'system'), IFNULL(@app_side, 'system'));

DROP TRIGGER IF EXISTS trg_book_au;
CREATE TRIGGER trg_book_au AFTER UPDATE ON book FOR EACH ROW
INSERT INTO db_change_log (table_name, operation, row_pk, old_data, new_data, actor, actor_side)
VALUES ('book', 'UPDATE', CAST(NEW.book_id AS CHAR),
        JSON_OBJECT('book_id', OLD.book_id, 'isbn', OLD.isbn, 'title', OLD.title, 'author', OLD.author, 'publisher', OLD.publisher, 'category', OLD.category, 'publish_date', OLD.publish_date, 'total_copies', OLD.total_copies, 'borrowed_count', OLD.borrowed_count, 'available_count', OLD.available_count, 'cover', OLD.cover, 'status', OLD.status, 'create_time', OLD.create_time),
        JSON_OBJECT('book_id', NEW.book_id, 'isbn', NEW.isbn, 'title', NEW.title, 'author', NEW.author, 'publisher', NEW.publisher, 'category', NEW.category, 'publish_date', NEW.publish_date, 'total_copies', NEW.total_copies, 'borrowed_count', NEW.borrowed_count, 'available_count', NEW.available_count, 'cover', NEW.cover, 'status', NEW.status, 'create_time', NEW.create_time),
        IFNULL(@app_actor, 'system'), IFNULL(@app_side, 'system'));

DROP TRIGGER IF EXISTS trg_book_ad;
CREATE TRIGGER trg_book_ad AFTER DELETE ON book FOR EACH ROW
INSERT INTO db_change_log (table_name, operation, row_pk, old_data, new_data, actor, actor_side)
VALUES ('book', 'DELETE', CAST(OLD.book_id AS CHAR),
        JSON_OBJECT('book_id', OLD.book_id, 'isbn', OLD.isbn, 'title', OLD.title, 'author', OLD.author, 'publisher', OLD.publisher, 'category', OLD.category, 'publish_date', OLD.publish_date, 'total_copies', OLD.total_copies, 'borrowed_count', OLD.borrowed_count, 'available_count', OLD.available_count, 'cover', OLD.cover, 'status', OLD.status, 'create_time', OLD.create_time),
        NULL,
        IFNULL(@app_actor, 'system'), IFNULL(@app_side, 'system'));

-- ---------- borrow_record ----------
DROP TRIGGER IF EXISTS trg_borrow_record_ai;
CREATE TRIGGER trg_borrow_record_ai AFTER INSERT ON borrow_record FOR EACH ROW
INSERT INTO db_change_log (table_name, operation, row_pk, old_data, new_data, actor, actor_side)
VALUES ('borrow_record', 'INSERT', CAST(NEW.borrow_id AS CHAR), NULL,
        JSON_OBJECT('borrow_id', NEW.borrow_id, 'reader_id', NEW.reader_id, 'book_id', NEW.book_id, 'borrow_date', NEW.borrow_date, 'due_date', NEW.due_date, 'return_date', NEW.return_date, 'renew_count', NEW.renew_count, 'status', NEW.status),
        IFNULL(@app_actor, 'system'), IFNULL(@app_side, 'system'));

DROP TRIGGER IF EXISTS trg_borrow_record_au;
CREATE TRIGGER trg_borrow_record_au AFTER UPDATE ON borrow_record FOR EACH ROW
INSERT INTO db_change_log (table_name, operation, row_pk, old_data, new_data, actor, actor_side)
VALUES ('borrow_record', 'UPDATE', CAST(NEW.borrow_id AS CHAR),
        JSON_OBJECT('borrow_id', OLD.borrow_id, 'reader_id', OLD.reader_id, 'book_id', OLD.book_id, 'borrow_date', OLD.borrow_date, 'due_date', OLD.due_date, 'return_date', OLD.return_date, 'renew_count', OLD.renew_count, 'status', OLD.status),
        JSON_OBJECT('borrow_id', NEW.borrow_id, 'reader_id', NEW.reader_id, 'book_id', NEW.book_id, 'borrow_date', NEW.borrow_date, 'due_date', NEW.due_date, 'return_date', NEW.return_date, 'renew_count', NEW.renew_count, 'status', NEW.status),
        IFNULL(@app_actor, 'system'), IFNULL(@app_side, 'system'));

DROP TRIGGER IF EXISTS trg_borrow_record_ad;
CREATE TRIGGER trg_borrow_record_ad AFTER DELETE ON borrow_record FOR EACH ROW
INSERT INTO db_change_log (table_name, operation, row_pk, old_data, new_data, actor, actor_side)
VALUES ('borrow_record', 'DELETE', CAST(OLD.borrow_id AS CHAR),
        JSON_OBJECT('borrow_id', OLD.borrow_id, 'reader_id', OLD.reader_id, 'book_id', OLD.book_id, 'borrow_date', OLD.borrow_date, 'due_date', OLD.due_date, 'return_date', OLD.return_date, 'renew_count', OLD.renew_count, 'status', OLD.status),
        NULL,
        IFNULL(@app_actor, 'system'), IFNULL(@app_side, 'system'));

-- ---------- reservation ----------
DROP TRIGGER IF EXISTS trg_reservation_ai;
CREATE TRIGGER trg_reservation_ai AFTER INSERT ON reservation FOR EACH ROW
INSERT INTO db_change_log (table_name, operation, row_pk, old_data, new_data, actor, actor_side)
VALUES ('reservation', 'INSERT', CAST(NEW.reservation_id AS CHAR), NULL,
        JSON_OBJECT('reservation_id', NEW.reservation_id, 'reader_id', NEW.reader_id, 'book_id', NEW.book_id, 'reserve_time', NEW.reserve_time, 'status', NEW.status, 'notify_time', NEW.notify_time),
        IFNULL(@app_actor, 'system'), IFNULL(@app_side, 'system'));

DROP TRIGGER IF EXISTS trg_reservation_au;
CREATE TRIGGER trg_reservation_au AFTER UPDATE ON reservation FOR EACH ROW
INSERT INTO db_change_log (table_name, operation, row_pk, old_data, new_data, actor, actor_side)
VALUES ('reservation', 'UPDATE', CAST(NEW.reservation_id AS CHAR),
        JSON_OBJECT('reservation_id', OLD.reservation_id, 'reader_id', OLD.reader_id, 'book_id', OLD.book_id, 'reserve_time', OLD.reserve_time, 'status', OLD.status, 'notify_time', OLD.notify_time),
        JSON_OBJECT('reservation_id', NEW.reservation_id, 'reader_id', NEW.reader_id, 'book_id', NEW.book_id, 'reserve_time', NEW.reserve_time, 'status', NEW.status, 'notify_time', NEW.notify_time),
        IFNULL(@app_actor, 'system'), IFNULL(@app_side, 'system'));

DROP TRIGGER IF EXISTS trg_reservation_ad;
CREATE TRIGGER trg_reservation_ad AFTER DELETE ON reservation FOR EACH ROW
INSERT INTO db_change_log (table_name, operation, row_pk, old_data, new_data, actor, actor_side)
VALUES ('reservation', 'DELETE', CAST(OLD.reservation_id AS CHAR),
        JSON_OBJECT('reservation_id', OLD.reservation_id, 'reader_id', OLD.reader_id, 'book_id', OLD.book_id, 'reserve_time', OLD.reserve_time, 'status', OLD.status, 'notify_time', OLD.notify_time),
        NULL,
        IFNULL(@app_actor, 'system'), IFNULL(@app_side, 'system'));

-- ---------- fine ----------
DROP TRIGGER IF EXISTS trg_fine_ai;
CREATE TRIGGER trg_fine_ai AFTER INSERT ON fine FOR EACH ROW
INSERT INTO db_change_log (table_name, operation, row_pk, old_data, new_data, actor, actor_side)
VALUES ('fine', 'INSERT', CAST(NEW.fine_id AS CHAR), NULL,
        JSON_OBJECT('fine_id', NEW.fine_id, 'reader_id', NEW.reader_id, 'borrow_id', NEW.borrow_id, 'amount', NEW.amount, 'status', NEW.status, 'reason', NEW.reason, 'create_time', NEW.create_time, 'pay_time', NEW.pay_time),
        IFNULL(@app_actor, 'system'), IFNULL(@app_side, 'system'));

DROP TRIGGER IF EXISTS trg_fine_au;
CREATE TRIGGER trg_fine_au AFTER UPDATE ON fine FOR EACH ROW
INSERT INTO db_change_log (table_name, operation, row_pk, old_data, new_data, actor, actor_side)
VALUES ('fine', 'UPDATE', CAST(NEW.fine_id AS CHAR),
        JSON_OBJECT('fine_id', OLD.fine_id, 'reader_id', OLD.reader_id, 'borrow_id', OLD.borrow_id, 'amount', OLD.amount, 'status', OLD.status, 'reason', OLD.reason, 'create_time', OLD.create_time, 'pay_time', OLD.pay_time),
        JSON_OBJECT('fine_id', NEW.fine_id, 'reader_id', NEW.reader_id, 'borrow_id', NEW.borrow_id, 'amount', NEW.amount, 'status', NEW.status, 'reason', NEW.reason, 'create_time', NEW.create_time, 'pay_time', NEW.pay_time),
        IFNULL(@app_actor, 'system'), IFNULL(@app_side, 'system'));

DROP TRIGGER IF EXISTS trg_fine_ad;
CREATE TRIGGER trg_fine_ad AFTER DELETE ON fine FOR EACH ROW
INSERT INTO db_change_log (table_name, operation, row_pk, old_data, new_data, actor, actor_side)
VALUES ('fine', 'DELETE', CAST(OLD.fine_id AS CHAR),
        JSON_OBJECT('fine_id', OLD.fine_id, 'reader_id', OLD.reader_id, 'borrow_id', OLD.borrow_id, 'amount', OLD.amount, 'status', OLD.status, 'reason', OLD.reason, 'create_time', OLD.create_time, 'pay_time', OLD.pay_time),
        NULL,
        IFNULL(@app_actor, 'system'), IFNULL(@app_side, 'system'));

-- ---------- credit_log ----------
DROP TRIGGER IF EXISTS trg_credit_log_ai;
CREATE TRIGGER trg_credit_log_ai AFTER INSERT ON credit_log FOR EACH ROW
INSERT INTO db_change_log (table_name, operation, row_pk, old_data, new_data, actor, actor_side)
VALUES ('credit_log', 'INSERT', CAST(NEW.log_id AS CHAR), NULL,
        JSON_OBJECT('log_id', NEW.log_id, 'reader_id', NEW.reader_id, 'change_value', NEW.change_value, 'credit_after', NEW.credit_after, 'reason', NEW.reason, 'create_time', NEW.create_time),
        IFNULL(@app_actor, 'system'), IFNULL(@app_side, 'system'));

DROP TRIGGER IF EXISTS trg_credit_log_au;
CREATE TRIGGER trg_credit_log_au AFTER UPDATE ON credit_log FOR EACH ROW
INSERT INTO db_change_log (table_name, operation, row_pk, old_data, new_data, actor, actor_side)
VALUES ('credit_log', 'UPDATE', CAST(NEW.log_id AS CHAR),
        JSON_OBJECT('log_id', OLD.log_id, 'reader_id', OLD.reader_id, 'change_value', OLD.change_value, 'credit_after', OLD.credit_after, 'reason', OLD.reason, 'create_time', OLD.create_time),
        JSON_OBJECT('log_id', NEW.log_id, 'reader_id', NEW.reader_id, 'change_value', NEW.change_value, 'credit_after', NEW.credit_after, 'reason', NEW.reason, 'create_time', NEW.create_time),
        IFNULL(@app_actor, 'system'), IFNULL(@app_side, 'system'));

DROP TRIGGER IF EXISTS trg_credit_log_ad;
CREATE TRIGGER trg_credit_log_ad AFTER DELETE ON credit_log FOR EACH ROW
INSERT INTO db_change_log (table_name, operation, row_pk, old_data, new_data, actor, actor_side)
VALUES ('credit_log', 'DELETE', CAST(OLD.log_id AS CHAR),
        JSON_OBJECT('log_id', OLD.log_id, 'reader_id', OLD.reader_id, 'change_value', OLD.change_value, 'credit_after', OLD.credit_after, 'reason', OLD.reason, 'create_time', OLD.create_time),
        NULL,
        IFNULL(@app_actor, 'system'), IFNULL(@app_side, 'system'));

-- ---------- operation_log ----------
DROP TRIGGER IF EXISTS trg_operation_log_ai;
CREATE TRIGGER trg_operation_log_ai AFTER INSERT ON operation_log FOR EACH ROW
INSERT INTO db_change_log (table_name, operation, row_pk, old_data, new_data, actor, actor_side)
VALUES ('operation_log', 'INSERT', CAST(NEW.op_id AS CHAR), NULL,
        JSON_OBJECT('op_id', NEW.op_id, 'admin_id', NEW.admin_id, 'admin_name', NEW.admin_name, 'operation', NEW.operation, 'detail', NEW.detail, 'ip', NEW.ip, 'create_time', NEW.create_time),
        IFNULL(@app_actor, 'system'), IFNULL(@app_side, 'system'));

DROP TRIGGER IF EXISTS trg_operation_log_au;
CREATE TRIGGER trg_operation_log_au AFTER UPDATE ON operation_log FOR EACH ROW
INSERT INTO db_change_log (table_name, operation, row_pk, old_data, new_data, actor, actor_side)
VALUES ('operation_log', 'UPDATE', CAST(NEW.op_id AS CHAR),
        JSON_OBJECT('op_id', OLD.op_id, 'admin_id', OLD.admin_id, 'admin_name', OLD.admin_name, 'operation', OLD.operation, 'detail', OLD.detail, 'ip', OLD.ip, 'create_time', OLD.create_time),
        JSON_OBJECT('op_id', NEW.op_id, 'admin_id', NEW.admin_id, 'admin_name', NEW.admin_name, 'operation', NEW.operation, 'detail', NEW.detail, 'ip', NEW.ip, 'create_time', NEW.create_time),
        IFNULL(@app_actor, 'system'), IFNULL(@app_side, 'system'));

DROP TRIGGER IF EXISTS trg_operation_log_ad;
CREATE TRIGGER trg_operation_log_ad AFTER DELETE ON operation_log FOR EACH ROW
INSERT INTO db_change_log (table_name, operation, row_pk, old_data, new_data, actor, actor_side)
VALUES ('operation_log', 'DELETE', CAST(OLD.op_id AS CHAR),
        JSON_OBJECT('op_id', OLD.op_id, 'admin_id', OLD.admin_id, 'admin_name', OLD.admin_name, 'operation', OLD.operation, 'detail', OLD.detail, 'ip', OLD.ip, 'create_time', OLD.create_time),
        NULL,
        IFNULL(@app_actor, 'system'), IFNULL(@app_side, 'system'));

-- ---------- review ----------
DROP TRIGGER IF EXISTS trg_review_ai;
CREATE TRIGGER trg_review_ai AFTER INSERT ON review FOR EACH ROW
INSERT INTO db_change_log (table_name, operation, row_pk, old_data, new_data, actor, actor_side)
VALUES ('review', 'INSERT', CAST(NEW.review_id AS CHAR), NULL,
        JSON_OBJECT('review_id', NEW.review_id, 'book_id', NEW.book_id, 'reader_id', NEW.reader_id, 'rating', NEW.rating, 'content', NEW.content, 'create_time', NEW.create_time),
        IFNULL(@app_actor, 'system'), IFNULL(@app_side, 'system'));

DROP TRIGGER IF EXISTS trg_review_au;
CREATE TRIGGER trg_review_au AFTER UPDATE ON review FOR EACH ROW
INSERT INTO db_change_log (table_name, operation, row_pk, old_data, new_data, actor, actor_side)
VALUES ('review', 'UPDATE', CAST(NEW.review_id AS CHAR),
        JSON_OBJECT('review_id', OLD.review_id, 'book_id', OLD.book_id, 'reader_id', OLD.reader_id, 'rating', OLD.rating, 'content', OLD.content, 'create_time', OLD.create_time),
        JSON_OBJECT('review_id', NEW.review_id, 'book_id', NEW.book_id, 'reader_id', NEW.reader_id, 'rating', NEW.rating, 'content', NEW.content, 'create_time', NEW.create_time),
        IFNULL(@app_actor, 'system'), IFNULL(@app_side, 'system'));

DROP TRIGGER IF EXISTS trg_review_ad;
CREATE TRIGGER trg_review_ad AFTER DELETE ON review FOR EACH ROW
INSERT INTO db_change_log (table_name, operation, row_pk, old_data, new_data, actor, actor_side)
VALUES ('review', 'DELETE', CAST(OLD.review_id AS CHAR),
        JSON_OBJECT('review_id', OLD.review_id, 'book_id', OLD.book_id, 'reader_id', OLD.reader_id, 'rating', OLD.rating, 'content', OLD.content, 'create_time', OLD.create_time),
        NULL,
        IFNULL(@app_actor, 'system'), IFNULL(@app_side, 'system'));

-- ---------- fine_appeal ----------
DROP TRIGGER IF EXISTS trg_fine_appeal_ai;
CREATE TRIGGER trg_fine_appeal_ai AFTER INSERT ON fine_appeal FOR EACH ROW
INSERT INTO db_change_log (table_name, operation, row_pk, old_data, new_data, actor, actor_side)
VALUES ('fine_appeal', 'INSERT', CAST(NEW.appeal_id AS CHAR), NULL,
        JSON_OBJECT('appeal_id', NEW.appeal_id, 'fine_id', NEW.fine_id, 'reader_id', NEW.reader_id, 'reason', NEW.reason, 'status', NEW.status, 'handle_note', NEW.handle_note, 'create_time', NEW.create_time, 'handle_time', NEW.handle_time),
        IFNULL(@app_actor, 'system'), IFNULL(@app_side, 'system'));

DROP TRIGGER IF EXISTS trg_fine_appeal_au;
CREATE TRIGGER trg_fine_appeal_au AFTER UPDATE ON fine_appeal FOR EACH ROW
INSERT INTO db_change_log (table_name, operation, row_pk, old_data, new_data, actor, actor_side)
VALUES ('fine_appeal', 'UPDATE', CAST(NEW.appeal_id AS CHAR),
        JSON_OBJECT('appeal_id', OLD.appeal_id, 'fine_id', OLD.fine_id, 'reader_id', OLD.reader_id, 'reason', OLD.reason, 'status', OLD.status, 'handle_note', OLD.handle_note, 'create_time', OLD.create_time, 'handle_time', OLD.handle_time),
        JSON_OBJECT('appeal_id', NEW.appeal_id, 'fine_id', NEW.fine_id, 'reader_id', NEW.reader_id, 'reason', NEW.reason, 'status', NEW.status, 'handle_note', NEW.handle_note, 'create_time', NEW.create_time, 'handle_time', NEW.handle_time),
        IFNULL(@app_actor, 'system'), IFNULL(@app_side, 'system'));

DROP TRIGGER IF EXISTS trg_fine_appeal_ad;
CREATE TRIGGER trg_fine_appeal_ad AFTER DELETE ON fine_appeal FOR EACH ROW
INSERT INTO db_change_log (table_name, operation, row_pk, old_data, new_data, actor, actor_side)
VALUES ('fine_appeal', 'DELETE', CAST(OLD.appeal_id AS CHAR),
        JSON_OBJECT('appeal_id', OLD.appeal_id, 'fine_id', OLD.fine_id, 'reader_id', OLD.reader_id, 'reason', OLD.reason, 'status', OLD.status, 'handle_note', OLD.handle_note, 'create_time', OLD.create_time, 'handle_time', OLD.handle_time),
        NULL,
        IFNULL(@app_actor, 'system'), IFNULL(@app_side, 'system'));

-- ---------- notice ----------
DROP TRIGGER IF EXISTS trg_notice_ai;
CREATE TRIGGER trg_notice_ai AFTER INSERT ON notice FOR EACH ROW
INSERT INTO db_change_log (table_name, operation, row_pk, old_data, new_data, actor, actor_side)
VALUES ('notice', 'INSERT', CAST(NEW.notice_id AS CHAR), NULL,
        JSON_OBJECT('notice_id', NEW.notice_id, 'title', NEW.title, 'category', NEW.category, 'summary', NEW.summary, 'content', NEW.content, 'publish_time', NEW.publish_time),
        IFNULL(@app_actor, 'system'), IFNULL(@app_side, 'system'));

DROP TRIGGER IF EXISTS trg_notice_au;
CREATE TRIGGER trg_notice_au AFTER UPDATE ON notice FOR EACH ROW
INSERT INTO db_change_log (table_name, operation, row_pk, old_data, new_data, actor, actor_side)
VALUES ('notice', 'UPDATE', CAST(NEW.notice_id AS CHAR),
        JSON_OBJECT('notice_id', OLD.notice_id, 'title', OLD.title, 'category', OLD.category, 'summary', OLD.summary, 'content', OLD.content, 'publish_time', OLD.publish_time),
        JSON_OBJECT('notice_id', NEW.notice_id, 'title', NEW.title, 'category', NEW.category, 'summary', NEW.summary, 'content', NEW.content, 'publish_time', NEW.publish_time),
        IFNULL(@app_actor, 'system'), IFNULL(@app_side, 'system'));

DROP TRIGGER IF EXISTS trg_notice_ad;
CREATE TRIGGER trg_notice_ad AFTER DELETE ON notice FOR EACH ROW
INSERT INTO db_change_log (table_name, operation, row_pk, old_data, new_data, actor, actor_side)
VALUES ('notice', 'DELETE', CAST(OLD.notice_id AS CHAR),
        JSON_OBJECT('notice_id', OLD.notice_id, 'title', OLD.title, 'category', OLD.category, 'summary', OLD.summary, 'content', OLD.content, 'publish_time', OLD.publish_time),
        NULL,
        IFNULL(@app_actor, 'system'), IFNULL(@app_side, 'system'));

