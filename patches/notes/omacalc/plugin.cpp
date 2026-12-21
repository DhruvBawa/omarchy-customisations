#include <QQmlExtensionPlugin>
#include <qqml.h>
#include "backend.h"
class NotesOmacalcPlugin : public QQmlExtensionPlugin {
    Q_OBJECT
    Q_PLUGIN_METADATA(IID QQmlExtensionInterface_iid)
public:
    void registerTypes(const char *uri) override {
        qmlRegisterType<Backend>(uri, 1, 0, "OmacalcBackend");
    }
};
#include "plugin.moc"
