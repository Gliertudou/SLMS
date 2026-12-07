package com.gzlg.slms.dao;

import com.gzlg.slms.entity.Book;

import java.util.List;

/**
 * 图书数据访问接口（组员B负责：检索/详情）
 * 注意：本接口只声明新增功能所需方法，不改动组员A已有 DAO。
 */
public interface BookDao {

    /**
     * 组合条件分页检索（读者端只查上架图书 status=1）
     *
     * @param title         书名关键字（模糊，可为空）
     * @param author        作者关键字（模糊，可为空）
     * @param category      分类关键字（模糊，可为空）
     * @param onlyAvailable 是否仅看可借（available_count > 0）
     * @param offset        起始行号
     * @param limit         每页条数
     */
    List<Book> search(String title, String author, String category,
                      boolean onlyAvailable, int offset, int limit);

    /**
     * 与 search 相同条件的总记录数（分页用）
     */
    int countSearch(String title, String author, String category, boolean onlyAvailable);

    /**
     * 上架图书的分类列表（检索下拉框用）
     */
    List<String> listCategories();

    /**
     * 按主键查询图书（详情页、借书校验用）
     * 不过滤 status，下架图书也返回，由调用方决定是否允许借阅/展示
     */
    Book findById(int bookId);
}
