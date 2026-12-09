package com.gzlg.slms.service.impl;

import com.gzlg.slms.dao.BookDao;
import com.gzlg.slms.dao.impl.BookDaoImpl;
import com.gzlg.slms.entity.Book;
import com.gzlg.slms.service.RecommendService;

import java.util.ArrayList;
import java.util.Arrays;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

/**
 * 图书推荐业务实现
 * <p>
 * 推荐策略：学院 → 兴趣分类映射，再按「借阅热度 + 评分 + 可借数」加权取书；
 * 兴趣分类图书不足 {@link #RECOMMEND_SIZE} 本时，用全站热门图书补齐。
 */
public class RecommendServiceImpl implements RecommendService {

    private final BookDao bookDao = new BookDaoImpl();

    /**
     * 学院 → 兴趣分类映射表。
     * 学院名做「包含」匹配，例如「计算机学院」与「计算机科学与技术学院」都命中「计算机」。
     */
    private static final List<CollegeRule> COLLEGE_RULES = Arrays.asList(
            new CollegeRule("计算机", "计算机"),
            new CollegeRule("电子信息", "计算机"),
            new CollegeRule("软件", "计算机"),
            new CollegeRule("人工智能", "计算机"),
            new CollegeRule("外国语", "外语", "文学"),
            new CollegeRule("外语", "外语", "文学"),
            new CollegeRule("经济", "经济", "管理"),
            new CollegeRule("管理", "经济", "管理"),
            new CollegeRule("机械", "科学", "计算机"),
            new CollegeRule("电气", "科学", "计算机"),
            new CollegeRule("自动化", "计算机", "科学"),
            new CollegeRule("艺术", "艺术"),
            new CollegeRule("设计", "艺术"),
            new CollegeRule("文学", "文学"),
            new CollegeRule("历史", "历史"),
            new CollegeRule("哲学", "哲学"),
            new CollegeRule("教育", "教育"),
            new CollegeRule("心理", "心理")
    );

    @Override
    public List<Book> recommend(String college, int excludeBookId) {
        List<String> categories = mapCategories(college);

        List<Book> result = new ArrayList<Book>();
        List<Book> matched = bookDao.recommend(categories, excludeBookId, RECOMMEND_SIZE);
        result.addAll(matched);

        // 兴趣分类图书不足时，用全站热门补齐（排除已选中的和排除ID）
        if (result.size() < RECOMMEND_SIZE) {
            List<Book> hot = bookDao.recommend(null, excludeBookId, RECOMMEND_SIZE);
            for (Book book : hot) {
                if (result.size() >= RECOMMEND_SIZE) {
                    break;
                }
                if (!containsId(result, book.getBookId())) {
                    result.add(book);
                }
            }
        }
        return result;
    }

    /**
     * 学院名 → 兴趣分类列表；未命中任何规则或学院为空时返回 null（表示全站热门）。
     */
    private List<String> mapCategories(String college) {
        if (college == null || college.trim().isEmpty()) {
            return null;
        }
        String c = college.trim();
        for (CollegeRule rule : COLLEGE_RULES) {
            if (c.contains(rule.keyword)) {
                return rule.categories;
            }
        }
        return null;
    }

    private boolean containsId(List<Book> books, int bookId) {
        for (Book b : books) {
            if (b.getBookId() == bookId) {
                return true;
            }
        }
        return false;
    }

    /**
     * 学院关键词 → 兴趣分类规则
     */
    private static final class CollegeRule {
        final String keyword;
        final List<String> categories;

        CollegeRule(String keyword, String... categories) {
            this.keyword = keyword;
            this.categories = Arrays.asList(categories);
        }
    }
}
