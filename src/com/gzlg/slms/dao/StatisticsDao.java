package com.gzlg.slms.dao;

import com.gzlg.slms.common.BorrowRank;
import com.gzlg.slms.common.DailyStat;
import com.gzlg.slms.common.OverdueItem;
import com.gzlg.slms.common.Overview;
import com.gzlg.slms.entity.Book;

import java.util.List;

/**
 * 统计报表数据访问接口（组员D：借阅排行/逾期清单/按日借还量/藏量对比）
 */
public interface StatisticsDao {

    /** 借阅排行：按借阅次数倒序取前 N 本 */
    List<BorrowRank> topBorrowed(int limit);

    /** 逾期未还清单（status=3） */
    List<OverdueItem> overdueList();

    /** 按日借还量（借出日期与归还日期合并统计） */
    List<DailyStat> dailyBorrowReturn();

    /** 图书藏量与在借量对比（全部图书） */
    List<Book> stockCompare();

    /** 后台首页数据概览（图书/读者/在借/待处理预约/未缴罚金 数量） */
    Overview overview();
}
