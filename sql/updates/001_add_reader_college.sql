-- ============================================================
-- 组员C 阶段3：读者管理需按「学院」组合查询
-- reader 表新增 college 列（在 email 之后）
-- 执行一次即可；执行前请确认已连接 SLMS 库
-- ============================================================
USE SLMS;

ALTER TABLE reader ADD COLUMN college VARCHAR(50) COMMENT '学院' AFTER email;

-- 为已有测试读者回填学院，便于验证组合查询
UPDATE reader SET college = '计算机学院'   WHERE reader_id IN (1, 3);
UPDATE reader SET college = '外国语学院'   WHERE reader_id IN (2, 4);
UPDATE reader SET college = '经济管理学院' WHERE reader_id = 5;
