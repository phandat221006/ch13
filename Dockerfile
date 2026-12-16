FROM tomcat:9.0-jdk21-temurin

WORKDIR /app

COPY src/java /app/src/java
COPY src/conf /app/src/conf
COPY web /usr/local/tomcat/webapps/ROOT

# Download EclipseLink, JPA API, and PostgreSQL JDBC driver
RUN mkdir -p /usr/local/tomcat/webapps/ROOT/WEB-INF/lib \
             /usr/local/tomcat/webapps/ROOT/WEB-INF/classes/META-INF \
    && curl -fsSL -o /usr/local/tomcat/webapps/ROOT/WEB-INF/lib/eclipselink-2.7.12.jar \
       https://repo1.maven.org/maven2/org/eclipse/persistence/eclipselink/2.7.12/eclipselink-2.7.12.jar \
    && curl -fsSL -o /usr/local/tomcat/webapps/ROOT/WEB-INF/lib/jakarta.persistence-2.2.3.jar \
       https://repo1.maven.org/maven2/org/eclipse/persistence/jakarta.persistence/2.2.3/jakarta.persistence-2.2.3.jar \
    && curl -fsSL -o /usr/local/tomcat/webapps/ROOT/WEB-INF/lib/postgresql-42.5.4.jar \
       https://repo1.maven.org/maven2/org/postgresql/postgresql/42.5.4/postgresql-42.5.4.jar

# Compile Java sources and copy persistence.xml
RUN find /app/src/java -name "*.java" > /app/sources.txt \
    && javac -encoding UTF-8 \
       -cp "/usr/local/tomcat/lib/servlet-api.jar:/usr/local/tomcat/webapps/ROOT/WEB-INF/lib/*" \
       -d /usr/local/tomcat/webapps/ROOT/WEB-INF/classes \
       @/app/sources.txt \
    && cp /app/src/conf/persistence.xml /usr/local/tomcat/webapps/ROOT/WEB-INF/classes/META-INF/persistence.xml \
    && rm -rf /app

EXPOSE 8080

CMD ["sh", "-c", "sed -i \"s/port=\\\"8080\\\"/port=\\\"${PORT:-8080}\\\"/g\" /usr/local/tomcat/conf/server.xml && catalina.sh run"]
