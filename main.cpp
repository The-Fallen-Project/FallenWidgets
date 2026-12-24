#include <QGuiApplication>
#include <QQmlApplicationEngine>
#include <QQuickWindow>

int main(int argc, char *argv[])
{
    QCoreApplication::setAttribute(Qt::AA_EnableHighDpiScaling);

    QGuiApplication app(argc, argv);

    QQmlApplicationEngine engine;
    engine.addImportPath(QStringLiteral("qrc:/qml"));
    engine.load(QUrl(QStringLiteral("qrc:/qml/Main.qml")));

    if (engine.rootObjects().isEmpty())
        return -1;

    // Force transparency on the native window
    if (QQuickWindow *window = qobject_cast<QQuickWindow *>(engine.rootObjects().first())) {
        window->setFlags(Qt::FramelessWindowHint | Qt::Tool |
                         Qt::WindowStaysOnBottomHint | Qt::WindowDoesNotAcceptFocus);
        window->setColor(Qt::transparent);
        window->setClearBeforeRendering(true);
    }

    return app.exec();
}
