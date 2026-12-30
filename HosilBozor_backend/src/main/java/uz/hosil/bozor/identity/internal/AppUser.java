package uz.hosil.bozor.identity.internal;

import jakarta.persistence.Entity;
import jakarta.persistence.EnumType;
import jakarta.persistence.Enumerated;
import jakarta.persistence.Id;
import jakarta.persistence.PostLoad;
import jakarta.persistence.PostPersist;
import jakarta.persistence.Transient;
import java.time.Instant;
import java.util.UUID;
import org.springframework.data.domain.Persistable;

@Entity
class AppUser implements Persistable<UUID> {

    enum Role { USER, STAFF }

    @Id
    private UUID id;
    private String phone;
    private String name;
    private String language;
    @Enumerated(EnumType.STRING)
    private Role role;
    private boolean active;
    private Instant createdAt;
    @Transient
    private boolean fresh;

    protected AppUser() {
    }

    AppUser(String phone, Instant now) {
        this.id = UUID.randomUUID();
        this.phone = phone;
        this.language = "uz";
        this.role = Role.USER;
        this.active = true;
        this.createdAt = now;
        this.fresh = true;
    }

    void rename(String name) {
        this.name = name;
    }

    void speak(String language) {
        this.language = language;
    }

    @Override
    public UUID getId() {
        return id;
    }

    String phone() {
        return phone;
    }

    String name() {
        return name;
    }

    String language() {
        return language;
    }

    Role role() {
        return role;
    }

    boolean active() {
        return active;
    }

    @Override
    public boolean isNew() {
        return fresh;
    }

    @PostLoad
    @PostPersist
    void saved() {
        fresh = false;
    }
}
