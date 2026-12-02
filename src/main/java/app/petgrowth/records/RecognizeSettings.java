package app.petgrowth.records;

import app.petgrowth.common.Api;
import java.util.Map;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.stereotype.Component;

@Component
public class RecognizeSettings {
    private final String modelVersion;
    private final int sampleMinCount;
    private final double threshold;
    private final double diffThreshold;
    private final int candidateLimit;

    public RecognizeSettings(
            @Value("${app.recognize.model-version:mobilenet-v3-small-fp32-1024-v1}") String modelVersion,
            @Value("${app.recognize.sample-min-count:5}") int sampleMinCount,
            @Value("${app.recognize.threshold:0.78}") double threshold,
            @Value("${app.recognize.diff-threshold:0.05}") double diffThreshold,
            @Value("${app.recognize.candidate-limit:2}") int candidateLimit) {
        this.modelVersion = modelVersion;
        this.sampleMinCount = sampleMinCount;
        this.threshold = threshold;
        this.diffThreshold = diffThreshold;
        this.candidateLimit = candidateLimit;
    }

    public String modelVersion() {
        return modelVersion;
    }

    public int sampleMinCount() {
        return sampleMinCount;
    }

    Map<String, Object> payload() {
        return Api.fields("modelVersion", modelVersion, "sampleMinCount", sampleMinCount,
                "threshold", threshold, "diffThreshold", diffThreshold, "candidateLimit", candidateLimit);
    }
}
