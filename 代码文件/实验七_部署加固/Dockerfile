FROM tomcat:9-jdk11-temurin
RUN rm -rf /usr/local/tomcat/webapps/ROOT
COPY target/ProjectSong.war /usr/local/tomcat/webapps/ROOT.war
ENV CATALINA_OPTS="-Ddb.url=jdbc:mysql://db:3306/song_db?useUnicode=true&characterEncoding=UTF-8"
EXPOSE 8080
CMD ["catalina.sh", "run"]
