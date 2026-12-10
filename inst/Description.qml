import QtQuick
import JASP.Module

Description
{
    name: "jaspMfrmr"
    title: qsTr("MFRM & G-theory")
    description: qsTr("Beta module for scoring sheets, many-facet measures and rating plans.")
    version: "0.1.0"
    author: "Ryuya Komuro"
    maintainer: "Ryuya Komuro"
    website: "https://github.com/Ryuya-dot-com/jaspMfrmr"
    license: "GPL (>= 2)"
    icon: "wright-map.png"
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
        title: qsTr("G-study and D-study")
        func: "generalizability"
        qml: "Generalizability.qml"
    }
}
