package com.gzlg.slms.common;

import java.io.Serializable;

/**
 * 一条记录修改前后的字段级差异，供“修改日志”详情页逐字段展示。
 */
public class FieldDiff implements Serializable {
    private static final long serialVersionUID = 1L;

    private final String field;      // 字段名
    private final String oldValue;   // 修改前值（null 表示无）
    private final String newValue;   // 修改后值
    private final String status;     // 新增 / 删除 / 修改 / 未变

    public FieldDiff(String field, String oldValue, String newValue, String status) {
        this.field = field;
        this.oldValue = oldValue;
        this.newValue = newValue;
        this.status = status;
    }

    public String getField() {
        return field;
    }

    public String getOldValue() {
        return oldValue;
    }

    public String getNewValue() {
        return newValue;
    }

    public String getStatus() {
        return status;
    }

    /** 是否为发生变化的字段（JSP 中用于高亮） */
    public boolean isChanged() {
        return !"未变".equals(status);
    }
}
