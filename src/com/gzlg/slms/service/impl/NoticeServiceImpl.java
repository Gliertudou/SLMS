package com.gzlg.slms.service.impl;

import com.gzlg.slms.dao.NoticeDao;
import com.gzlg.slms.dao.impl.NoticeDaoImpl;
import com.gzlg.slms.entity.Notice;
import com.gzlg.slms.service.NoticeService;

import java.util.List;

/**
 * 图书馆管理规则公告业务实现
 */
public class NoticeServiceImpl implements NoticeService {

    private final NoticeDao noticeDao = new NoticeDaoImpl();

    @Override
    public List<Notice> listAll() {
        return noticeDao.listAll();
    }

    @Override
    public Notice getById(int noticeId) {
        return noticeDao.findById(noticeId);
    }
}
