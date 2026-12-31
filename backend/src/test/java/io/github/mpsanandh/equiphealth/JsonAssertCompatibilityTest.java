package io.github.mpsanandh.equiphealth;

import org.junit.jupiter.api.Test;
import org.skyscreamer.jsonassert.JSONAssert;
import org.skyscreamer.jsonassert.JSONCompareMode;

import static org.junit.jupiter.api.Assertions.assertThrows;

class JsonAssertCompatibilityTest {

    @Test
    void shouldMatchEquivalentEquipmentJson() {

        String expected = """
                {
                    "equipmentId": "EQ-001",
                    "status": "HEALTHY"
                }
                """;

        String actual = """
                {
                    "status": "HEALTHY",
                    "equipmentId": "EQ-001"
                }
                """;

        JSONAssert.assertEquals(
            expected,
            actual,
            JSONCompareMode.STRICT
        );
    }

    @Test
    void shouldDetectDifferentEquipmentStatus() {

        String expected = """
                {"status": "HEALTHY"}
                """;

        String actual = """
                {"status": "CRITICAL"}
                """;

        assertThrows(AssertionError.class, () ->
            JSONAssert.assertEquals(
                expected,
                actual,
                JSONCompareMode.STRICT
            )
        );
    }
}
