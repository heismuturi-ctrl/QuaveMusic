
/**
 * QUAVEMUSIC DATABASE CONNECTION TEST
 */

async function testQuaveMusicConnection() {
    try {
        const { data, error } = await window.quaveSupabase
            .from("profiles")
            .select("id")
            .limit(1);

        if (error) {
            throw error;
        }

        console.log("QUAVEMUSIC DATABASE CONNECTION SUCCESSFUL");
        console.log("Profiles table is accessible.");
        console.log("Test result:", data);

    } catch (error) {
        console.error("QUAVEMUSIC DATABASE CONNECTION FAILED");
        console.error(error.message);
    }
}

testQuaveMusicConnection();
