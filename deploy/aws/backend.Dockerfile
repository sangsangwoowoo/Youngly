FROM gradle:8.14.5-jdk17 AS build

WORKDIR /home/gradle/project
COPY --chown=gradle:gradle youngly-backend/ ./
RUN gradle --no-daemon clean war

FROM tomcat:9.0-jdk17-temurin

RUN rm -rf /usr/local/tomcat/webapps/*
COPY --from=build /home/gradle/project/build/libs/youngly.war /usr/local/tomcat/webapps/ROOT.war
EXPOSE 8080
