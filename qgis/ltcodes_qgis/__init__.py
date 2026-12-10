"""Lithuanian Codes Validator - QGIS plugin entry point."""


def classFactory(iface):  # noqa: N802 (QGIS API name)
    from .plugin import LtCodesPlugin
    return LtCodesPlugin(iface)
