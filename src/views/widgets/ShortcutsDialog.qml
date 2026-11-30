import QtQuick
import QtQuick.Controls

import org.mauikit.controls as Maui

Maui.InfoDialog
{
    id: control
    padding: 0
    spacing: Maui.Style.space.small
    width: parent ? Math.min(implicitWidth, parent.width - leftMargin - rightMargin) : implicitWidth
    height: parent ? Math.min(implicitHeight, parent.height - topMargin - bottomMargin) : implicitHeight
    Binding
    {
        target: control.contentItem
        property: "rightPadding"
        value: Maui.Style.contentMargins + control.contentItem.effectiveScrollBarWidth
    }
    Binding
    {
        target: control.footer
        property: "padding"
        value: Maui.Style.contentMargins
    }

    title: i18n("Shortcuts")

    Maui.SectionGroup
    {
        template.leftPadding: 0
        leftPadding: 0
        rightPadding: 0
        title: i18n("General")

        Maui.FlexSectionItem
        {
            flat: true
            leftPadding: 0
            rightPadding: 0
            label1.text: i18n("Open Files")

            Maui.ToolActions
            {
                checkable: false
                autoExclusive: false

                Action { text: "Ctrl" }
                Action { text: "O" }
            }
        }

        Maui.FlexSectionItem
        {
            flat: true
            leftPadding: 0
            rightPadding: 0
            label1.text: i18n("Recent Files")

            Maui.ToolActions
            {
                checkable: false
                autoExclusive: false

                Action { text: "Ctrl" }
                Action { text: "Shift" }
                Action { text: "R" }
            }
        }

        Maui.FlexSectionItem
        {
            flat: true
            leftPadding: 0
            rightPadding: 0
            label1.text: i18n("New Document")

            Maui.ToolActions
            {
                checkable: false
                autoExclusive: false

                Action { text: "Ctrl" }
                Action { text: "N" }
            }
        }

        Maui.FlexSectionItem
        {
            flat: true
            leftPadding: 0
            rightPadding: 0
            label1.text: i18n("Close Tab")

            Maui.ToolActions
            {
                checkable: false
                autoExclusive: false

                Action { text: "Ctrl" }
                Action { text: "W" }
            }
        }

        Maui.FlexSectionItem
        {
            flat: true
            leftPadding: 0
            rightPadding: 0
            label1.text: i18n("Show Shortcuts")

            Maui.ToolActions
            {
                checkable: false
                autoExclusive: false

                Action { text: "Ctrl" }
                Action { text: "/" }
            }
        }

        Maui.FlexSectionItem
        {
            flat: true
            leftPadding: 0
            rightPadding: 0
            label1.text: i18n("Settings")

            Maui.ToolActions
            {
                checkable: false
                autoExclusive: false

                Action { text: "Ctrl" }
                Action { text: "," }
            }
        }
    }

    Maui.SectionGroup
    {
        template.leftPadding: 0
        leftPadding: 0
        rightPadding: 0
        title: i18n("Document")

        Maui.FlexSectionItem
        {
            flat: true
            leftPadding: 0
            rightPadding: 0
            label1.text: i18n("Save")

            Maui.ToolActions
            {
                checkable: false
                autoExclusive: false

                Action { text: "Ctrl" }
                Action { text: "S" }
            }
        }

        Maui.FlexSectionItem
        {
            flat: true
            leftPadding: 0
            rightPadding: 0
            label1.text: i18n("Save As")

            Maui.ToolActions
            {
                checkable: false
                autoExclusive: false

                Action { text: "Ctrl" }
                Action { text: "Shift" }
                Action { text: "S" }
            }
        }

        Maui.FlexSectionItem
        {
            flat: true
            leftPadding: 0
            rightPadding: 0
            label1.text: i18n("Find")

            Maui.ToolActions
            {
                checkable: false
                autoExclusive: false

                Action { text: "Ctrl" }
                Action { text: "F" }
            }
        }

        Maui.FlexSectionItem
        {
            flat: true
            leftPadding: 0
            rightPadding: 0
            label1.text: i18n("Replace")

            Maui.ToolActions
            {
                checkable: false
                autoExclusive: false

                Action { text: "Ctrl" }
                Action { text: "R" }
            }
        }

        Maui.FlexSectionItem
        {
            flat: true
            leftPadding: 0
            rightPadding: 0
            label1.text: i18n("Go to Line")

            Maui.ToolActions
            {
                checkable: false
                autoExclusive: false

                Action { text: "Ctrl" }
                Action { text: "L" }
            }
        }

        Maui.FlexSectionItem
        {
            flat: true
            leftPadding: 0
            rightPadding: 0
            label1.text: i18n("Toggle Document Stats")

            Maui.ToolActions
            {
                checkable: false
                autoExclusive: false

                Action { text: "Ctrl" }
                Action { text: "J" }
            }
        }
    }

    Maui.SectionGroup
    {
        template.leftPadding: 0
        leftPadding: 0
        rightPadding: 0
        title: i18n("View")

        Maui.FlexSectionItem
        {
            flat: true
            leftPadding: 0
            rightPadding: 0
            label1.text: i18n("Toggle Split View")

            Maui.ToolActions
            {
                checkable: false
                autoExclusive: false

                Action { text: "F3" }
            }
        }

        Maui.FlexSectionItem
        {
            flat: true
            leftPadding: 0
            rightPadding: 0
            label1.text: i18n("Close Recent Files View")

            Maui.ToolActions
            {
                checkable: false
                autoExclusive: false

                Action { text: "Esc" }
            }
        }
    }
}
