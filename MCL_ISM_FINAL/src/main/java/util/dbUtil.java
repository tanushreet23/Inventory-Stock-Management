package util;

import java.sql.Connection;
import java.sql.DriverManager;
import java.util.Properties;
import java.io.InputStream;

public class dbUtil {

    private static Connection conn;

    public static Connection getConnection() throws Exception {
        if (conn == null || conn.isClosed()) {
            Properties props = new Properties();

            // Load db.properties file from classpath
            InputStream in = dbUtil.class.getClassLoader().getResourceAsStream("db.properties");
            if (in == null) {
                throw new Exception("db.properties file not found in classpath!");
            }
            props.load(in);

            String driver = props.getProperty("db.driver");
            String url = props.getProperty("db.url");
            String username = props.getProperty("db.username");
            String password = props.getProperty("db.password");

            System.out.println("Loading DB driver: " + driver);
            Class.forName(driver);

            System.out.println("Connecting to DB: " + url + " with user: " + username);
            conn = DriverManager.getConnection(url, username, password);

            System.out.println("Database connection established successfully.");
        }
        return conn;
    }

    public static void closeConnection() {
        if (conn != null) {
            try {
                if (!conn.isClosed()) {
                    conn.close();
                    System.out.println("Database connection closed.");
                }
            } catch (Exception e) {
                System.err.println("Error closing connection: " + e.getMessage());
            }
        }
    }
}
