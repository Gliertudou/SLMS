package com.gzlg.slms.dao;

import com.gzlg.slms.entity.Notice;

import java.util.List;

/**
 * 图书馆管理规则公告数据访问接口
 */
public interface NoticeDao {

    /**
     * 查询全部公告，按发布时间倒序
     */
    List<Notice> listAll();

    /**
     * 按主键查询公告（无则返回 null）
     */
    Notice findById(int noticeId);
}
