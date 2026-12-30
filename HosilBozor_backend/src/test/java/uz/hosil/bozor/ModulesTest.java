package uz.hosil.bozor;

import org.junit.jupiter.api.Test;
import org.springframework.modulith.core.ApplicationModules;

class ModulesTest {

    @Test
    void modulesUseOnlyEachOthersPublicParts() {
        ApplicationModules.of(BozorApplication.class).verify();
    }
}
