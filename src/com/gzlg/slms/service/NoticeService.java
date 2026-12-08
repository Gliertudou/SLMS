package com.gzlg.slms.service;

import com.gzlg.slms.entity.Notice;

import java.util.List;

/**
 * 图书馆管理规则公告业务接口
 */
public interface NoticeService {

    /**
     * 全部公告（按发布时间倒序）
     */
    List<Notice> listAll();

    /**
     * 按主键查询（无则返回 null）
     */
    Notice getById(int noticeId);
}
