package com.gzlg.slms.service.impl;

import com.gzlg.slms.dao.CreditLogDao;
import com.gzlg.slms.dao.impl.CreditLogDaoImpl;
import com.gzlg.slms.entity.CreditLog;
import com.gzlg.slms.service.CreditService;

import java.util.ArrayList;
import java.util.List;

/**
 * 信用分流水业务实现
 */
public class CreditServiceImpl implements CreditService {

    private final CreditLogDao creditLogDao = new CreditLogDaoImpl();

    @Override
    public List<CreditLog> myCreditLogs(int readerId) {
        if (readerId <= 0) {
            return new ArrayList<CreditLog>();
        }
        return creditLogDao.findByReader(readerId);
    }
}
