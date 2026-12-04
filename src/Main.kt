import com.sun.net.httpserver.HttpServer
import java.net.InetSocketAddress

fun getFeatureFlag(): Boolean {
    val flagValue = true
    return flagValue
}



fun main() {
    val port = 8080
    val server = HttpServer.create(InetSocketAddress(port), 0)

    val flagText = if (getFeatureFlag()) {
        "The flag is on"
    } else {
        "The flag is off"
    }

    val htmlContent = """
        <!DOCTYPE html>
        <html lang="en">
        <head>
            <meta charset="UTF-8">
            <title>Hello World</title>
            <style>
                body {
                    display: flex;
                    justify-content: center;
                    align-items: center;
                    height: 100vh;
                    margin: 0;
                    font-family: system-ui, sans-serif;
                }
            </style>
        </head>
        <body>
            <h1>Hello World</h1>
            <br>
            <p>$flagText</p>
        </body>
        </html>
    """.trimIndent()

    server.createContext("/") { exchange ->
        val responseBytes = htmlContent.toByteArray(Charsets.UTF_8)
        exchange.responseHeaders.set("Content-Type", "text/html; charset=UTF-8")
        exchange.sendResponseHeaders(200, responseBytes.size.toLong())
        exchange.responseBody.use { os ->
            os.write(responseBytes)
        }
    }

    server.executor = null // Creates a default executor
    server.start()
    println("Server running at http://localhost:$port")
}