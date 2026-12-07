package com.gzlg.slms.service.impl;

import com.gzlg.slms.common.BorrowRank;
import com.gzlg.slms.common.DailyStat;
import com.gzlg.slms.common.OverdueItem;
import com.gzlg.slms.common.Overview;
import com.gzlg.slms.dao.StatisticsDao;
import com.gzlg.slms.dao.impl.StatisticsDaoImpl;
import com.gzlg.slms.entity.Book;
import com.gzlg.slms.service.StatisticsService;

import java.util.List;

/**
 * 统计报表业务实现
 */
public class StatisticsServiceImpl implements StatisticsService {

    private static final int DEFAULT_TOP = 10;

    private final StatisticsDao statisticsDao = new StatisticsDaoImpl();

    @Override
    public List<BorrowRank> topBorrowed(int limit) {
        int n = limit <= 0 ? DEFAULT_TOP : limit;
        return statisticsDao.topBorrowed(n);
    }

    @Override
    public List<OverdueItem> overdueList() {
        return statisticsDao.overdueList();
    }

    @Override
    public List<DailyStat> dailyBorrowReturn() {
        return statisticsDao.dailyBorrowReturn();
    }

    @Override
    public List<Book> stockCompare() {
        return statisticsDao.stockCompare();
    }

    @Override
    public Overview overview() {
        return statisticsDao.overview();
    }
}
