package io.github.mpsanandh.equiphealth;

import org.flywaydb.core.Flyway;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.boot.test.context.TestConfiguration;
import org.springframework.boot.testcontainers.service.connection.ServiceConnection;
import org.springframework.context.annotation.Bean;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.test.context.ActiveProfiles;
import org.testcontainers.mysql.MySQLContainer;

import static org.junit.jupiter.api.Assertions.assertEquals;

@SpringBootTest
@ActiveProfiles("test")
class EquipHealthBackendApplicationTests {

    @TestConfiguration(proxyBeanMethods = false)
    static class MySqlTestConfiguration {

        @Bean
        @ServiceConnection
        MySQLContainer mysqlContainer() {
            return new MySQLContainer("mysql:8.4.13")
                .withDatabaseName("equiphealth_test")
                .withCommand(
                    "mysqld",
                    "--character-set-server=utf8mb4",
                    "--collation-server=utf8mb4_0900_bin"
                );
        }
    }

    @Test
    void contextLoadsWithIsolatedMySql(
        @Autowired JdbcTemplate jdbcTemplate,
        @Autowired Flyway flyway) {

        JdbcTemplate migrationJdbcTemplate =
            new JdbcTemplate(flyway.getConfiguration().getDataSource());

        assertEquals(
            "equiphealth_test",
            jdbcTemplate.queryForObject("SELECT DATABASE()", String.class)
        );

        assertEquals(
            "equiphealth_test",
            migrationJdbcTemplate.queryForObject("SELECT DATABASE()", String.class)
        );
    }
}
