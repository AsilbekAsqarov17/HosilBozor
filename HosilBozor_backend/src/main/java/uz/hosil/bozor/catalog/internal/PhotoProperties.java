package uz.hosil.bozor.catalog.internal;

import java.nio.file.Path;
import org.springframework.boot.context.properties.ConfigurationProperties;

@ConfigurationProperties("hosil.photos")
record PhotoProperties(Path folder, int maxPerListing) {
}
