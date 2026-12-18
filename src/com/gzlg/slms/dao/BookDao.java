package com.gzlg.slms.dao;

import com.gzlg.slms.entity.Book;

import java.util.List;

/**
 * 图书数据访问接口（组员B：读者端检索；组员C：后台 CRUD/藏量）
 */
public interface BookDao {

    // ==================== 组员B：读者端检索 ====================

    List<Book> search(String title, String author, String category,
                      boolean onlyAvailable, int offset, int limit);

    int countSearch(String title, String author, String category, boolean onlyAvailable);

    List<String> listCategories();

    /**
     * 推荐查询：在指定分类中，按「借阅热度 + 平均评分 + 可借数」加权排序取前 limit 本
     * （仅统计上架图书；categories 为空或 null 时按全站热门）
     *
     * @param categories 兴趣分类列表（可能为空）
     * @param excludeBookId 排除的图书ID（0 表示不排除）
     * @param limit 返回条数
     */
    List<Book> recommend(List<String> categories, int excludeBookId, int limit);

    // ==================== 组员C：后台 CRUD/藏量 ====================

    int insert(Book book);

    int update(Book book);

    int delete(int bookId);

    /**
     * 统计图书的关联记录数（借阅记录 + 预约 + 评论）
     * 用于判断能否物理删除：有任一关联记录时受外键约束只能逻辑删除
     */
    int countReferences(int bookId);

    /**
     * 逻辑删除图书：status 置为 2（已删除），并在同一事务中取消该书待处理预约
     * （status 1 等待 / 2 已通知 → 3 已取消），保留借阅/罚金/评论等历史数据
     */
    int logicalDelete(int bookId);

    int updateStatus(int bookId, int status);

    Book findByIsbn(String isbn);

    List<Book> findByKeyword(String keyword);

    /**
     * 统计某图书的在借记录数（status=1借出 / 3逾期未还）
     */
    int countActiveBorrows(int bookId);

    /**
     * 更新藏量与状态（增加藏量/遗失登记/损坏报损时使用）
     */
    int updateStock(int bookId, int totalCopies, int availableCount, int status);

    // ==================== 共用 ====================

    /**
     * 按主键查询（B/C 共用：详情页、借书校验、后台编辑回填）
     */
    Book findById(int bookId);
}
