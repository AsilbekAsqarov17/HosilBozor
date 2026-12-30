package uz.hosil.bozor.catalog.internal;

import java.util.List;
import org.springframework.jdbc.core.simple.JdbcClient;
import org.springframework.stereotype.Component;

@Component
class Categories {

    record Category(String id, String parentId, String nameUz, String nameRu) {
    }

    private final JdbcClient db;

    Categories(JdbcClient db) {
        this.db = db;
    }

    List<Category> all() {
        return db.sql("SELECT id, parent_id, name_uz, name_ru FROM category ORDER BY parent_id NULLS FIRST, sort_order")
                .query(Category.class).list();
    }

    /** Produce is listed under a product, such as "tomato", not under a group, such as "vegetables". */
    boolean isProduct(String id) {
        return db.sql("SELECT count(*) FROM category WHERE id = :id AND parent_id IS NOT NULL")
                .param("id", id).query(Integer.class).single() > 0;
    }
}
