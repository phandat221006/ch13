package murach.data;

import java.net.URI;
import java.util.HashMap;
import java.util.Map;
import javax.persistence.EntityManagerFactory;
import javax.persistence.Persistence;

public class DBUtil {
    private static final EntityManagerFactory emf = createEntityManagerFactory();

    private static EntityManagerFactory createEntityManagerFactory() {
        String databaseUrl = System.getenv("DATABASE_URL");
        if (databaseUrl != null && !databaseUrl.isEmpty()) {
            try {
                URI dbUri = new URI(databaseUrl);
                String[] userInfo = dbUri.getUserInfo().split(":", 2);
                String username = userInfo[0];
                String password = userInfo.length > 1 ? userInfo[1] : "";
                int port = dbUri.getPort() > 0 ? dbUri.getPort() : 5432;
                String jdbcUrl = "jdbc:postgresql://" + dbUri.getHost() + ":" + port + dbUri.getPath();

                Map<String, String> props = new HashMap<>();
                props.put("javax.persistence.jdbc.url", jdbcUrl);
                props.put("javax.persistence.jdbc.user", username);
                props.put("javax.persistence.jdbc.password", password);
                props.put("javax.persistence.jdbc.driver", "org.postgresql.Driver");
                return Persistence.createEntityManagerFactory("emailListPU", props);
            } catch (Exception e) {
                throw new RuntimeException("Failed to parse DATABASE_URL", e);
            }
        }
        return Persistence.createEntityManagerFactory("emailListPU");
    }

    public static EntityManagerFactory getEmFactory() {
        return emf;
    }
}