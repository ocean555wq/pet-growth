package app.petgrowth.media;

import app.petgrowth.common.Api;
import app.petgrowth.common.Values;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.core.io.FileSystemResource;
import org.springframework.core.io.Resource;
import org.springframework.stereotype.Component;
import org.springframework.web.multipart.MultipartFile;

import javax.imageio.ImageIO;
import javax.imageio.ImageReadParam;
import javax.imageio.ImageReader;
import javax.imageio.stream.ImageInputStream;
import java.awt.Graphics2D;
import java.awt.RenderingHints;
import java.awt.image.BufferedImage;
import java.io.IOException;
import java.io.InputStream;
import java.nio.ByteBuffer;
import java.nio.charset.StandardCharsets;
import java.nio.file.Files;
import java.nio.file.Path;
import java.time.format.DateTimeFormatter;
import java.util.Iterator;
import java.util.Set;
import java.util.UUID;
import java.util.concurrent.TimeUnit;
import java.util.concurrent.atomic.AtomicBoolean;
import java.util.stream.Stream;

@Component
class MediaFiles {
    private static final Logger LOGGER = LoggerFactory.getLogger(MediaFiles.class);
    private static final long MAX_BYTES = 10L * 1024 * 1024;
    private static final long MAX_PIXELS = 50_000_000L;
    private static final int MAX_EDGE = 16_384;
    private static final int THUMB_EDGE = 512;
    private static final DateTimeFormatter MONTH = DateTimeFormatter.ofPattern("yyyyMM");
    private static final Set<String> HEIC_BRANDS = Set.of(
            "heic", "heix", "hevc", "hevx", "heim", "heis", "hevm", "hevs"
    );

    private final Path root;
    private final String heifConvert;

    MediaFiles(@Value("${app.media.storage-root:./data/uploads}") String root,
               @Value("${app.media.heif-convert:${HEIF_CONVERT:heif-convert}}") String heifConvert) {
        this.root = Path.of(root).toAbsolutePath().normalize();
        this.heifConvert = heifConvert;
    }

    Stored store(long familyId, MultipartFile file) {
        if (file == null || file.isEmpty() || file.getSize() > MAX_BYTES) {
            throw Api.fail(422, 50201, "请选择不超过 10 MB 的照片");
        }

        Path staging = null;
        Path original = null;
        Path thumbnail = null;
        boolean ready = false;
        try {
            Path stagingRoot = Files.createDirectories(root.resolve(".staging"));
            staging = Files.createTempDirectory(stagingRoot, "upload-");
            Path source = staging.resolve("source.heic");
            try (InputStream input = file.getInputStream()) {
                Files.copy(input, source);
            }
            long size = Files.size(source);
            Decoded decoded = decode(source, staging);

            Path renderedThumb = staging.resolve("thumbnail.png");
            writeThumbnail(decoded.image(), renderedThumb);
            Path directory = Path.of(Long.toString(familyId), MONTH.format(Values.now().toLocalDateTime()));
            Files.createDirectories(root.resolve(directory));
            String name = UUID.randomUUID().toString();
            Path originalRelative = directory.resolve(name + decoded.format().extension);
            Path thumbnailRelative = directory.resolve(name + "_thumb.png");
            original = root.resolve(originalRelative);
            thumbnail = root.resolve(thumbnailRelative);
            Files.move(source, original);
            Files.move(renderedThumb, thumbnail);
            ready = true;
            return new Stored(storageKey(originalRelative), storageKey(thumbnailRelative),
                    decoded.format().mime, size, decoded.width(), decoded.height());
        } catch (IOException ex) {
            LOGGER.error("Could not save photo files", ex);
            throw Api.fail(500, 90000, "无法保存照片文件");
        } finally {
            if (!ready) {
                delete(original);
                delete(thumbnail);
            }
            deleteStaging(staging);
        }
    }

    Resource load(String key) {
        Path candidate = root.resolve(key).normalize();
        if (!candidate.startsWith(root)) {
            throw Api.fail(404, 50001, "照片不存在");
        }
        try {
            Path path = candidate.toRealPath();
            if (path.startsWith(root.toRealPath()) && Files.isRegularFile(path) && Files.isReadable(path)) {
                return new FileSystemResource(path);
            }
        } catch (IOException ex) {
            LOGGER.debug("Could not read photo file", ex);
        }
        throw Api.fail(404, 50001, "照片不存在");
    }

    void discard(Stored files) {
        delete(root.resolve(files.original()));
        delete(root.resolve(files.thumbnail()));
    }

    private static Decoded decodeWithImageIo(Path source, Format required) throws IOException {
        try (ImageInputStream input = ImageIO.createImageInputStream(source.toFile())) {
            if (input == null) {
                throw Api.fail(422, 50201, "无法读取照片");
            }
            Iterator<ImageReader> readers = ImageIO.getImageReaders(input);
            if (!readers.hasNext()) {
                throw Api.fail(422, 50201, "仅支持有效的 JPEG、PNG 或 HEIC 照片");
            }
            ImageReader reader = readers.next();
            try {
                Format format = switch (reader.getFormatName().toLowerCase(java.util.Locale.ROOT)) {
                    case "jpeg", "jpg" -> Format.JPEG;
                    case "png" -> Format.PNG;
                    default -> throw Api.fail(422, 50201, "仅支持 JPEG、PNG 或 HEIC 照片");
                };
                if (required != null && required != format) {
                    throw Api.fail(422, 50201, "无法解码 HEIC 照片");
                }
                reader.setInput(input, true, true);
                int width = reader.getWidth(0);
                int height = reader.getHeight(0);
                if (width < 1 || height < 1 || (long) width * height > MAX_PIXELS
                        || Math.max(width, height) > MAX_EDGE) {
                    throw Api.fail(422, 50201, "照片像素尺寸超出限制");
                }

                AtomicBoolean warned = new AtomicBoolean(false);
                reader.addIIOReadWarningListener((sourceReader, warning) -> warned.set(true));
                ImageReadParam readParam = reader.getDefaultReadParam();
                int step = Math.max(1, Math.max(width, height) / THUMB_EDGE);
                readParam.setSourceSubsampling(step, step, 0, 0);
                BufferedImage image = reader.read(0, readParam);
                if (image == null || warned.get()) {
                    throw Api.fail(422, 50201, "照片文件损坏或不完整");
                }
                return new Decoded(format, width, height, image);
            } finally {
                reader.dispose();
            }
        }
    }

    private Decoded decode(Path source, Path staging) {
        try {
            if (!isHeic(source)) {
                return decodeWithImageIo(source, null);
            }
            Path output = staging.resolve("decoded.png");
            convertHeic(source, output);
            if (!Files.exists(output)) {
                try (Stream<Path> paths = Files.list(staging)) {
                    output = paths
                            .filter(path -> path.getFileName().toString().matches("decoded[-_]\\d+\\.png"))
                            .sorted()
                            .findFirst()
                            .orElseThrow(() -> Api.fail(422, 50201, "无法解码 HEIC 照片"));
                }
            }
            Decoded decoded = decodeWithImageIo(output, Format.PNG);
            return new Decoded(Format.HEIC, decoded.width(), decoded.height(), decoded.image());
        } catch (IOException ex) {
            throw Api.fail(422, 50201, "照片文件损坏或不完整");
        }
    }

    private static boolean isHeic(Path source) throws IOException {
        byte[] header;
        try (InputStream stream = Files.newInputStream(source)) {
            header = stream.readNBytes(512);
        }
        if (header.length < 16 || !fourCC(header, 4).equals("ftyp")) {
            return false;
        }
        long boxLength = Integer.toUnsignedLong(ByteBuffer.wrap(header).getInt());
        if (boxLength < 16) {
            return false;
        }
        if (HEIC_BRANDS.contains(fourCC(header, 8))) {
            return true;
        }
        for (int offset = 16; offset + 4 <= Math.min(header.length, boxLength); offset += 4) {
            if (HEIC_BRANDS.contains(fourCC(header, offset))) {
                return true;
            }
        }
        return false;
    }

    private static String fourCC(byte[] data, int offset) {
        return new String(data, offset, 4, StandardCharsets.US_ASCII);
    }

    private void convertHeic(Path source, Path output) {
        Process converter;
        try {
            converter = new ProcessBuilder(heifConvert, "--quiet", source.toString(), output.toString())
                    .redirectError(ProcessBuilder.Redirect.DISCARD)
                    .redirectOutput(ProcessBuilder.Redirect.DISCARD)
                    .start();
        } catch (IOException ex) {
            LOGGER.warn("HEIC decoder is not available: {}", heifConvert);
            throw Api.fail(422, 50201, "服务端未配置 HEIC 解码，请尝试上传 JPEG 或 PNG");
        }
        try {
            if (!converter.waitFor(12, TimeUnit.SECONDS)) {
                converter.destroyForcibly();
                throw Api.fail(422, 50201, "HEIC 照片解码超时");
            }
            if (converter.exitValue() != 0) {
                throw Api.fail(422, 50201, "无法解码 HEIC 照片");
            }
        } catch (InterruptedException ex) {
            converter.destroyForcibly();
            Thread.currentThread().interrupt();
            throw Api.fail(500, 90000, "照片处理已中断");
        }
    }

    private static void writeThumbnail(BufferedImage image, Path output) throws IOException {
        double scale = Math.min(1d, (double) THUMB_EDGE / Math.max(image.getWidth(), image.getHeight()));
        int width = Math.max(1, (int) Math.round(scale * image.getWidth()));
        int height = Math.max(1, (int) Math.round(scale * image.getHeight()));
        BufferedImage thumbnail = new BufferedImage(width, height, BufferedImage.TYPE_INT_ARGB);
        Graphics2D graphics = thumbnail.createGraphics();
        try {
            graphics.setRenderingHint(RenderingHints.KEY_INTERPOLATION, RenderingHints.VALUE_INTERPOLATION_BILINEAR);
            graphics.drawImage(image, 0, 0, width, height, null);
        } finally {
            graphics.dispose();
        }
        if (!ImageIO.write(thumbnail, "png", output.toFile())) {
            throw new IOException("PNG thumbnail writer is unavailable");
        }
    }

    private static String storageKey(Path relative) {
        return relative.toString().replace('\\', '/');
    }

    private static void deleteStaging(Path staging) {
        if (staging == null) {
            return;
        }
        try (var contents = Files.newDirectoryStream(staging)) {
            for (Path file : contents) {
                delete(file);
            }
        } catch (IOException ex) {
            LOGGER.warn("Could not clean a photo staging directory", ex);
        }
        delete(staging);
    }

    private static void delete(Path path) {
        if (path == null) {
            return;
        }
        try {
            Files.deleteIfExists(path);
        } catch (IOException ex) {
            LOGGER.warn("Could not clean a photo file", ex);
        }
    }

    record Stored(String original, String thumbnail, String mime, long size, int width, int height) {}

    private record Decoded(Format format, int width, int height, BufferedImage image) {}

    private enum Format {
        JPEG(".jpg", "image/jpeg"),
        PNG(".png", "image/png"),
        HEIC(".heic", "image/heic");

        private final String extension;
        private final String mime;

        Format(String extension, String mime) {
            this.extension = extension;
            this.mime = mime;
        }
    }
}
