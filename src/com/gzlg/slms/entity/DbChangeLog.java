package com.gzlg.slms.entity;

import java.io.Serializable;
import java.util.Date;

/**
 * 数据库修改审计实体，对应表 db_change_log
 * 由各表上的 AFTER INSERT / UPDATE / DELETE 触发器写入
 */
public class DbChangeLog implements Serializable {
    private static final long serialVersionUID = 1L;

    private long logId;            // 日志ID
    private String tableName;      // 被修改的表名
    private String operation;      // INSERT / UPDATE / DELETE
    private String rowPk;          // 被修改记录的主键值
    private String oldData;        // 修改前整行（JSON 文本）
    private String newData;        // 修改后整行（JSON 文本）
    private String actor;          // 操作者：reader:卡号 / admin:用户名 / system
    private String actorSide;      // 来源端：reader / admin / system
    private Date changeTime;       // 发生时间

    public long getLogId() {
        return logId;
    }

    public void setLogId(long logId) {
        this.logId = logId;
    }

    public String getTableName() {
        return tableName;
    }

    public void setTableName(String tableName) {
        this.tableName = tableName;
    }

    public String getOperation() {
        return operation;
    }

    public void setOperation(String operation) {
        this.operation = operation;
    }

    public String getRowPk() {
        return rowPk;
    }

    public void setRowPk(String rowPk) {
        this.rowPk = rowPk;
    }

    public String getOldData() {
        return oldData;
    }

    public void setOldData(String oldData) {
        this.oldData = oldData;
    }

    public String getNewData() {
        return newData;
    }

    public void setNewData(String newData) {
        this.newData = newData;
    }

    public String getActor() {
        return actor;
    }

    public void setActor(String actor) {
        this.actor = actor;
    }

    public String getActorSide() {
        return actorSide;
    }

    public void setActorSide(String actorSide) {
        this.actorSide = actorSide;
    }

    public Date getChangeTime() {
        return changeTime;
    }

    public void setChangeTime(Date changeTime) {
        this.changeTime = changeTime;
    }

    /** 供 JSP 直接显示的格式化时间（yyyy-MM-dd HH:mm:ss） */
    public String getChangeTimeText() {
        if (changeTime == null) {
            return "";
        }
        return new java.text.SimpleDateFormat("yyyy-MM-dd HH:mm:ss").format(changeTime);
    }
}
