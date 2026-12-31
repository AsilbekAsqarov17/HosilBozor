package uz.hosil.bozor.catalog.internal;

import com.drew.imaging.ImageMetadataReader;
import com.drew.imaging.ImageProcessingException;
import com.drew.metadata.MetadataException;
import com.drew.metadata.exif.ExifIFD0Directory;
import java.awt.Color;
import java.awt.Graphics2D;
import java.awt.RenderingHints;
import java.awt.geom.AffineTransform;
import java.awt.image.BufferedImage;
import java.io.ByteArrayInputStream;
import java.io.ByteArrayOutputStream;
import java.io.IOException;
import java.util.Iterator;
import java.util.Locale;
import java.util.Set;
import javax.imageio.IIOImage;
import javax.imageio.ImageIO;
import javax.imageio.ImageReadParam;
import javax.imageio.ImageReader;
import javax.imageio.ImageWriteParam;
import javax.imageio.ImageWriter;
import javax.imageio.stream.MemoryCacheImageInputStream;
import javax.imageio.stream.MemoryCacheImageOutputStream;
import uz.hosil.bozor.shared.ApiException;

/**
 * One photo as two new JPEG files. Only the picture itself is copied from the upload, so the place where it was taken
 * and anything else hidden in the file is gone.
 */
record PhotoImages(byte[] large, byte[] small) {

    static final int LARGE = 1600;
    static final int SMALL = 320;

    private static final Set<String> FORMATS = Set.of("jpeg", "png");
    /** A small file can unpack into a picture that fills the memory. */
    private static final long MAX_PIXELS = 60_000_000;

    static PhotoImages from(byte[] file) {
        try {
            BufferedImage picture = shrink(upright(read(file), orientation(file)), LARGE);
            return new PhotoImages(jpeg(picture), jpeg(shrink(picture, SMALL)));
        } catch (IOException | IllegalArgumentException | IndexOutOfBoundsException problem) {
            throw notAPhoto();
        }
    }

    private static BufferedImage read(byte[] file) throws IOException {
        try (var input = new MemoryCacheImageInputStream(new ByteArrayInputStream(file))) {
            Iterator<ImageReader> readers = ImageIO.getImageReaders(input);
            if (!readers.hasNext()) {
                throw notAPhoto();
            }
            ImageReader reader = readers.next();
            try {
                if (!FORMATS.contains(reader.getFormatName().toLowerCase(Locale.ROOT))) {
                    throw notAPhoto();
                }
                reader.setInput(input, true, true);
                int width = reader.getWidth(0);
                int height = reader.getHeight(0);
                if ((long) width * height > MAX_PIXELS) {
                    throw ApiException.invalid("photo_too_large");
                }
                ImageReadParam how = reader.getDefaultReadParam();
                int skip = Math.max(1, Math.max(width, height) / LARGE);
                how.setSourceSubsampling(skip, skip, 0, 0);
                return reader.read(0, how);
            } finally {
                reader.dispose();
            }
        }
    }

    /** Phones often save the picture on its side, with a note about how to turn it. */
    private static int orientation(byte[] file) {
        try {
            var note = ImageMetadataReader.readMetadata(new ByteArrayInputStream(file))
                    .getFirstDirectoryOfType(ExifIFD0Directory.class);
            return note == null || !note.containsTag(ExifIFD0Directory.TAG_ORIENTATION)
                    ? 1 : note.getInt(ExifIFD0Directory.TAG_ORIENTATION);
        } catch (IOException | ImageProcessingException | MetadataException problem) {
            return 1;
        }
    }

    private static BufferedImage upright(BufferedImage picture, int orientation) {
        int width = picture.getWidth();
        int height = picture.getHeight();
        // Each row of numbers says where the picture's x and y go.
        AffineTransform turn = switch (orientation) {
            case 2 -> new AffineTransform(-1, 0, 0, 1, width, 0);
            case 3 -> new AffineTransform(-1, 0, 0, -1, width, height);
            case 4 -> new AffineTransform(1, 0, 0, -1, 0, height);
            case 5 -> new AffineTransform(0, 1, 1, 0, 0, 0);
            case 6 -> new AffineTransform(0, 1, -1, 0, height, 0);
            case 7 -> new AffineTransform(0, -1, -1, 0, height, width);
            case 8 -> new AffineTransform(0, -1, 1, 0, 0, width);
            default -> new AffineTransform();
        };
        boolean onItsSide = orientation >= 5 && orientation <= 8;
        return draw(picture, turn, onItsSide ? height : width, onItsSide ? width : height);
    }

    /** Halves the picture until the last step is small, because one big step loses detail. */
    private static BufferedImage shrink(BufferedImage picture, int longest) {
        BufferedImage result = picture;
        while (Math.max(result.getWidth(), result.getHeight()) > longest) {
            int width = result.getWidth();
            int height = result.getHeight();
            double scale = Math.max(0.5, (double) longest / Math.max(width, height));
            int newWidth = Math.max(1, (int) Math.round(width * scale));
            int newHeight = Math.max(1, (int) Math.round(height * scale));
            result = draw(result, AffineTransform.getScaleInstance((double) newWidth / width, (double) newHeight / height),
                    newWidth, newHeight);
        }
        return result;
    }

    private static BufferedImage draw(BufferedImage picture, AffineTransform how, int width, int height) {
        BufferedImage result = new BufferedImage(width, height, BufferedImage.TYPE_INT_RGB);
        Graphics2D canvas = result.createGraphics();
        // Shows behind a see-through PNG.
        canvas.setColor(Color.WHITE);
        canvas.fillRect(0, 0, width, height);
        canvas.setRenderingHint(RenderingHints.KEY_INTERPOLATION, RenderingHints.VALUE_INTERPOLATION_BILINEAR);
        canvas.drawImage(picture, how, null);
        canvas.dispose();
        return result;
    }

    private static byte[] jpeg(BufferedImage picture) throws IOException {
        ImageWriter writer = ImageIO.getImageWritersByFormatName("jpeg").next();
        ByteArrayOutputStream file = new ByteArrayOutputStream();
        try (var output = new MemoryCacheImageOutputStream(file)) {
            ImageWriteParam how = writer.getDefaultWriteParam();
            how.setCompressionMode(ImageWriteParam.MODE_EXPLICIT);
            how.setCompressionQuality(0.82f);
            writer.setOutput(output);
            writer.write(null, new IIOImage(picture, null, null), how);
        } finally {
            writer.dispose();
        }
        return file.toByteArray();
    }

    private static ApiException notAPhoto() {
        return ApiException.invalid("photo_not_readable");
    }
}
