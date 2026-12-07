import QtQuick
import JASP.Module

Description
{
    name: "jaspMfrmr"
    title: qsTr("Many-Facet Rasch")
    description: qsTr("Inspect scoring sheets and estimate person and facet measures.")
    version: "0.1.0"
    author: "Ryuya Komuro"
    maintainer: "Ryuya Komuro"
    website: "https://github.com/Ryuya-dot-com/jaspMfrmr"
    license: "GPL (>= 2)"
    icon: "mfrmr.png"
    preloadData: true
    requiresData: true
    hasWrappers: true

    Analysis
    {
        title: qsTr("Many-Facet Rating Scale Model")
        func: "ratingScale"
        qml: "RatingScale.qml"
    }
    Analysis
    {
        title: qsTr("Generalizability and Decision Studies")
        func: "generalizability"
        qml: "Generalizability.qml"
    }
}
