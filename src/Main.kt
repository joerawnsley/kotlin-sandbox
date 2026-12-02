//TIP To <b>Run</b> code, press <shortcut actionId="Run"/> or
// click the <icon src="AllIcons.Actions.Execute"/> icon in the gutter.

fun getFeatureFlag(): Boolean {
    val flagValue = false
    return flagValue
}

val name = if (getFeatureFlag()) {
    "Kotlin v2"
} else {
    "Kotlin v1"
}

fun main() {
    println(buildString {
        append("Hello, ")
        append(name)
        append("!")
    })
}