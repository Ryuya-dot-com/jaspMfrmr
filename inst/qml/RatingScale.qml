import QtQuick
import JASP
import JASP.Controls

Form
{
    info: qsTr("Fit a many-facet rating scale model with common category thresholds by marginal or joint maximum likelihood.")

    DropDown
    {
        id: ratingFormat
        name: "layout"
        label: qsTr("Rating format")
        values: [
            { label: qsTr("One rating column"), value: "long" },
            { label: qsTr("One column per criterion"), value: "wide" }
        ]
    }

    VariablesForm
    {
        AvailableVariablesList { name: "allVariables" }

        AssignedVariablesList
        {
            name: "person"
            title: qsTr("Person ID")
            info: qsTr("Identifies the person whose performance was rated.")
            singleVariable: true
            allowedColumns: ["nominal", "ordinal", "scale"]
        }
        AssignedVariablesList
        {
            name: "rater"
            title: qsTr("Rater ID (optional)")
            info: qsTr("Select the rater here to inspect overlap. The rater is included as a model facet.")
            singleVariable: true
            allowedColumns: ["nominal", "ordinal", "scale"]
        }
        AssignedVariablesList
        {
            name: "responseId"
            title: qsTr("Performance ID (optional)")
            info: qsTr("Identifies the same essay or recording within a person across raters. Used to count shared performances.")
            singleVariable: true
            allowedColumns: ["nominal", "ordinal", "scale"]
        }
        AssignedVariablesList
        {
            name: "facets"
            title: qsTr("Other facets")
            info: qsTr("Select additional facets such as task. For long data include the criterion here. Higher facet measures correspond to lower expected ratings.")
            allowedColumns: ["nominal", "ordinal", "scale"]
        }
        AssignedVariablesList
        {
            name: "score"
            visible: ratingFormat.currentValue === "long"
            title: qsTr("Rating")
            info: qsTr("Integer rating for each observation. Ordinal category labels must give their numeric scores.")
            singleVariable: true
            allowedColumns: ["scale", "ordinal"]
        }
        AssignedVariablesList
        {
            name: "criteria"
            title: qsTr("Criterion score columns")
            info: qsTr("Select the integer rating columns. Each column name identifies a criterion. A blank cell is a missing rating.")
            visible: ratingFormat.currentValue === "wide"
            allowedColumns: ["scale", "ordinal"]
        }
    }

    CheckBox { name: "showAssignment"; label: qsTr("Show rating rows and rater overlap"); visible: ratingFormat.currentValue === "long" }
    CheckBox { name: "inspectOnly"; label: qsTr("Inspect assignments without fitting the model") }

    CheckBox
    {
        name: "specifyRange"
        label: qsTr("Specify possible rating range")
        info: qsTr("By default, the endpoints are the lowest and highest observed ratings. Enter the scoring rubric endpoints if either is absent.")
        IntegerField { name: "ratingMin"; label: qsTr("Minimum"); defaultValue: 0; negativeValues: true }
        IntegerField { name: "ratingMax"; label: qsTr("Maximum"); defaultValue: 4; negativeValues: true }
    }

    DropDown
    {
        id: calibrationMethod
        name: "estimationMethod"
        label: qsTr("Calibration method")
        values: [
            { label: qsTr("Marginal maximum likelihood (MML)"), value: "MML" },
            { label: qsTr("Joint maximum likelihood (JML)"), value: "JML" }
        ]
    }

    Section
    {
        title: qsTr("Adjusted scores")
        columns: 1
        CheckBox
        {
            name: "fairAverage"
            label: qsTr("Person fair averages")
            info: qsTr("Show the observed mean and Fair(M) on the original rating scale.")
            CheckBox
            {
                name: "commonPlan"
                label: qsTr("Score everyone on a common rating plan")
                DropDown
                {
                    id: planChoice
                    name: "planMode"
                    values: [
                        { label: qsTr("Equal weight to each distinct observed facet combination"), value: "observed" },
                        { label: qsTr("Specify combinations and weights"), value: "custom" }
                    ]
                }
                TextArea
                {
                    name: "planCells"
                    title: qsTr("Paste plan from a spreadsheet")
                    visible: planChoice.currentValue === "custom"
                    info: qsTr("Include a header for each model facet and optionally Weight. Paste tab-separated cells, with one row per combination.")
                    useTabAsSpaces: false
                }
            }
        }

    }
    Section
    {
        title: qsTr("Rating diagnostics")
        columns: 1
        DropDown
        {
            name: "fitStatistic"
            visible: calibrationMethod.currentValue === "MML"
            label: qsTr("Fit statistics in measure tables")
            values: [
                { label: qsTr("Posterior-integrated mean squares"), value: "posterior" },
                { label: qsTr("Plug-in mean squares (Table 7 style)"), value: "plugin" }
            ]
        }
        CheckBox { name: "unexpectedRatings"; label: qsTr("Unexpected ratings") }
        CheckBox { name: "raterAgreement"; label: qsTr("Exact agreement between raters") }
        CheckBox { name: "categoryUse"; label: qsTr("Use of rating categories") }
        CheckBox
        {
            name: "raterCriterionBias"
            label: qsTr("Rater-by-criterion bias")
            DropDown
            {
                name: "biasCriterion"
                visible: ratingFormat.currentValue === "long"
                label: qsTr("Criterion from Other facets")
                source: "facets"
                addEmptyValue: true
            }
        }
    }
    CheckBox
    {
        name: "saveScores"
        label: qsTr("Save person scores to the data")
        ComputedColumnField { name: "eapColumn"; visible: calibrationMethod.currentValue === "MML"; label: qsTr("Person EAP column"); placeholderText: "EAP" }
        ComputedColumnField { name: "jmlColumn"; visible: calibrationMethod.currentValue === "JML"; label: qsTr("Person JML measure column"); placeholderText: "PersonJML" }
        ComputedColumnField { name: "fairColumn"; label: qsTr("Fair(M) column"); placeholderText: "FairM" }
    }
    Section
    {
        title: qsTr("Plots")
        columns: 1
        CheckBox
        {
            name: "raterForest"
            label: qsTr("Rater severity (forest plot)")
            checked: true
            info: qsTr("Assign a Rater ID to show every rater on one logit scale, with an individual 95% interval.")
        }
        CheckBox { name: "wrightMap"; label: qsTr("Wright map"); info: qsTr("Show persons and facet levels on the common logit scale.") }
        CheckBox { name: "categoryCurves"; label: qsTr("Category probability curves"); info: qsTr("Show the model probability of each rating category across the latent scale.") }
        CheckBox
        {
            name: "residualPca"
            label: qsTr("Residual PCA (first contrast)")
            info: qsTr("Plot first-component loadings from correlations of person-averaged standardized residuals. A shared-person or variation problem can withhold an individual plot.")
            DropDown
            {
                name: "pcaGrouping"
                values: [
                    { label: qsTr("Each facet separately"), value: "facet" },
                    { label: qsTr("Joint rating contexts"), value: "overall" },
                    { label: qsTr("Both groupings"), value: "both" }
                ]
            }
        }
    }
    Section
    {
        title: qsTr("Advanced panel comparison")
        columns: 1
        CheckBox
        {
            name: "compareRaters"
            label: qsTr("Compare rater or panel severity (A minus B)")
            info: qsTr("Assign a Rater ID above. Select raters for each side. Each rater has equal weight within their panel.")
            VariablesForm
            {
                AvailableVariablesList { name: "availableRaters"; title: qsTr("Raters"); source: [{ name: "rater", use: "levels" }] }
                AssignedVariablesList { name: "panelA"; title: qsTr("Panel A") }
                AssignedVariablesList { name: "panelB"; title: qsTr("Panel B") }
            }
        }
    }

}
