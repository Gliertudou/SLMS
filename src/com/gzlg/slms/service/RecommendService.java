package com.gzlg.slms.service;

import com.gzlg.slms.entity.Book;

import java.util.List;

/**
 * 图书推荐服务接口
 * <p>
 * 推荐策略：根据读者所属学院，映射到其可能感兴趣的图书分类，
 * 再结合借阅热度、评分、可借状态，为读者生成个性化推荐列表。
 * 当兴趣分类图书不足时，用全站热门图书补齐。
 */
public interface RecommendService {

    /** 推荐结果条数 */
    int RECOMMEND_SIZE = 6;

    /**
     * 根据读者学院生成推荐图书列表
     *
     * @param college 读者学院（可能为 null 或未知学院，此时退回全站热门）
     * @param excludeBookId 需要排除的图书ID（如当前详情页，传 0 表示不排除）
     * @return 推荐图书列表（最多 {@link #RECOMMEND_SIZE} 本）
     */
    List<Book> recommend(String college, int excludeBookId);
}
