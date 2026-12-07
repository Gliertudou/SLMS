package com.gzlg.slms.service;

import com.gzlg.slms.common.BorrowRank;
import com.gzlg.slms.common.DailyStat;
import com.gzlg.slms.common.OverdueItem;
import com.gzlg.slms.common.Overview;
import com.gzlg.slms.entity.Book;

import java.util.List;

/**
 * 统计报表业务接口（组员D）
 */
public interface StatisticsService {

    List<BorrowRank> topBorrowed(int limit);

    List<OverdueItem> overdueList();

    List<DailyStat> dailyBorrowReturn();

    List<Book> stockCompare();

    /** 后台首页数据概览 */
    Overview overview();
}
