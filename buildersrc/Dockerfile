# Gradle daemon needs Java 21; the builder's Kotlin toolchain needs Java 17
FROM eclipse-temurin:17-jdk-jammy AS jdk17

FROM eclipse-temurin:21-jdk-jammy
COPY --from=jdk17 /opt/java/openjdk /opt/jdk17

ENV ANDROID_SDK_ROOT=/opt/android-sdk \
    ANDROID_HOME=/opt/android-sdk \
    BUILDER_TEMPLATE_DIR=/app/template \
    BUILDER_DATA_DIR=/app/builder-data \
    PORT=8080

RUN apt-get update && apt-get install -y --no-install-recommends curl unzip \
    && rm -rf /var/lib/apt/lists/*

RUN mkdir -p $ANDROID_SDK_ROOT/cmdline-tools \
    && curl -fsSL -o /tmp/tools.zip https://dl.google.com/android/repository/commandlinetools-linux-11076708_latest.zip \
    && unzip -q /tmp/tools.zip -d $ANDROID_SDK_ROOT/cmdline-tools \
    && mv $ANDROID_SDK_ROOT/cmdline-tools/cmdline-tools $ANDROID_SDK_ROOT/cmdline-tools/latest \
    && rm /tmp/tools.zip \
    && yes | $ANDROID_SDK_ROOT/cmdline-tools/latest/bin/sdkmanager --licenses > /dev/null \
    && $ANDROID_SDK_ROOT/cmdline-tools/latest/bin/sdkmanager "platform-tools" "platforms;android-36.1" "build-tools;36.0.0"

RUN mkdir -p /root/.gradle \
    && echo "org.gradle.java.installations.paths=/opt/jdk17,/opt/java/openjdk" > /root/.gradle/gradle.properties

WORKDIR /app
COPY . .
RUN sed -i 's/\r$//' gradlew template/gradlew \
    && chmod +x gradlew template/gradlew \
    && ./gradlew --no-daemon installDist

EXPOSE 8080
CMD ["./build/install/buildersrc/bin/buildersrc"]
