package com.gzlg.slms.common;

/**
 * 统一返回结果封装（Service 层返回，避免裸返回值难以表达失败原因）
 */
public class Result {

    private boolean success;
    private String msg;
    private Object data;

    public static Result ok() {
        return ok(null);
    }

    public static Result ok(Object data) {
        Result r = new Result();
        r.success = true;
        r.msg = "操作成功";
        r.data = data;
        return r;
    }

    public static Result fail(String msg) {
        Result r = new Result();
        r.success = false;
        r.msg = msg;
        return r;
    }

    public boolean isSuccess() {
        return success;
    }

    public void setSuccess(boolean success) {
        this.success = success;
    }

    public String getMsg() {
        return msg;
    }

    public void setMsg(String msg) {
        this.msg = msg;
    }

    public Object getData() {
        return data;
    }

    public void setData(Object data) {
        this.data = data;
    }
}
