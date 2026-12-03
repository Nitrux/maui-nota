import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

import org.mauikit.controls as Maui
import org.mauikit.filebrowsing as FB

Loader
{
    id: control

    property alias page : control.item

    onLoaded:
    {
        if(currentEditor)
            syncSidebar(currentEditor.fileUrl)
    }

    asynchronous: true
    active: control.visible || item

    sourceComponent: Maui.Page
    {
        property alias browser : browserView
        property int contextMenuIndex: -1

        function isNamedPlace(place)
        {
            return !!place && String(place.label).length > 0
        }

        function openFileFromSidebar(path)
        {
            const filePath = String(path)

            if(root.debugSidebarFlow)
            {
                console.log("[nota-debug] sidebar open file request",
                            "file=", filePath,
                            "browserDir=", String(browserView.currentPath))
            }

            Qt.callLater(() =>
            {
                if(root.debugSidebarFlow)
                {
                    console.log("[nota-debug] sidebar open file dispatch", filePath)
                }

                editorView.openTab(filePath)

                if(_sideBarView.sideBar.collapsed)
                    _sideBarView.sideBar.close()
            })
        }

        function currentContextItem()
        {
            if(contextMenuIndex < 0 || !browserView.currentFMModel || contextMenuIndex >= browserView.currentFMModel.count)
                return null

            return browserView.currentFMModel.get(contextMenuIndex)
        }

        function contextItemPath()
        {
            const item = currentContextItem()
            return item ? String(item.path) : ""
        }

        function contextItemIsDir()
        {
            const item = currentContextItem()
            return item ? item.isdir == "true" : false
        }

        function openContextItem()
        {
            const item = currentContextItem()
            if(!item)
                return

            if(item.isdir == "true")
            {
                browserView.openFolder(item.path)
            } else
            {
                openFileFromSidebar(item.path)
            }
        }

        clip: true
        Maui.Theme.colorSet: Maui.Theme.Window
        background: Rectangle
        {
            color: "transparent"
            radius: Maui.Style.radiusV
        }

        footerMargins: Maui.Style.defaultPadding
        footerContainer.leftMargin: leftMargin
        footerContainer.rightMargin: rightMargin
        footBar.leftPadding: footBar.padding - 6
        footBar.rightPadding: footBar.padding - 6
        footBar.middleContent: ComboBox
        {
            id: _placesComboBox
            Layout.fillWidth: true

            function syncCurrentIndex()
            {
                const currentPath = String(browserView.currentPath)
                for (let i = 0; i < placesModel.count; ++i)
                {
                    const place = placesModel.get(i)
                    if (String(place.path) === currentPath)
                    {
                        if (currentIndex !== i)
                            currentIndex = i
                        return
                    }
                }

                if (currentIndex !== -1)
                    currentIndex = -1
            }
            model: Maui.BaseModel
            {
                id: placesModel
                list: FB.PlacesList
                {
                    groups: [FB.FMList.PLACES_PATH]
                }
            }

            textRole: "label"
            displayText: currentIndex >= 0 ? currentText : (browserView.currentFMList ? browserView.currentFMList.pathName || String(browserView.currentPath) : "")
            delegate: ItemDelegate
            {
                required property string label
                required property string path

                width: parent ? parent.width : implicitWidth
                visible: label.length > 0
                height: visible ? implicitHeight : 0
                text: label
            }
            Component.onCompleted: syncCurrentIndex()

            Connections
            {
                target: placesModel
                function onCountChanged()
                {
                    _placesComboBox.syncCurrentIndex()
                }
            }

            Connections
            {
                target: browserView
                function onCurrentPathChanged()
                {
                    _placesComboBox.syncCurrentIndex()
                }
            }

            onActivated: (index) =>
            {
                const place = model.get(index)
                if(!isNamedPlace(place))
                    return

                if(root.debugSidebarFlow)
                {
                    console.log("[nota-debug] sidebar place activated", String(place.path), String(place.label))
                }

                currentIndex = index
                browserView.openFolder(place.path)
            }
        }
        headerMargins: Maui.Style.defaultPadding
        headerContainer.leftMargin: leftMargin
        headerContainer.rightMargin: rightMargin
        headBar.leftContent: Maui.ToolActions
        {
            expanded: true
            autoExclusive: false
            checkable: false
            display: ToolButton.IconOnly

            Action
            {
                text: i18n("Previous")
                icon.name: "go-previous"
                onTriggered : browserView.goBack()
            }

            Action
            {
                text: i18n("Up")
                icon.name: "go-up"
                onTriggered : browserView.goUp()
            }


            Action
            {
                text: i18n("Next")
                icon.name: "go-next"
                onTriggered: browserView.goForward()
            }
        }

        headBar.rightContent: [

            ToolButton
            {
                icon.name: "edit-find"
                checked: browserView.settings.searchBarVisible
                onClicked:
                {
                    browserView.settings.searchBarVisible = !browserView.settings.searchBarVisible
                }
            },

            Maui.ToolButtonMenu
            {
                icon.name: "view-sort"

                MenuItem
                {
                    text: i18n("Hidden Files")
                    icon.name: "view-hidden"
                    checked: browserView.settings.showHiddenFiles
                    checkable: true
                    onTriggered: browserView.settings.showHiddenFiles = !browserView.settings.showHiddenFiles
                }

                MenuSeparator {}

                MenuItem
                {
                    text: i18n("Show Folders First")
                    checked: browserView.settings.foldersFirst
                    checkable: true
                    onTriggered: browserView.settings.foldersFirst = !browserView.settings.foldersFirst
                }

                MenuSeparator {}

                MenuItem
                {
                    text: i18n("Type")
                    checked: browserView.settings.sortBy === FB.FMList.MIME
                    checkable: true
                    onTriggered: browserView.settings.sortBy = FB.FMList.MIME
                    autoExclusive: true
                }

                MenuItem
                {
                    text: i18n("Date")
                    checked:browserView.settings.sortBy === FB.FMList.DATE
                    checkable: true
                    onTriggered: browserView.settings.sortBy = FB.FMList.DATE
                    autoExclusive: true
                }

                MenuItem
                {
                    text: i18n("Modified")
                    checkable: true
                    checked: browserView.settings.sortBy === FB.FMList.MODIFIED
                    onTriggered: browserView.settings.sortBy = FB.FMList.MODIFIED
                    autoExclusive: true
                }

                MenuItem
                {
                    text: i18n("Size")
                    checkable: true
                    checked: browserView.settings.sortBy === FB.FMList.SIZE
                    onTriggered: browserView.settings.sortBy = FB.FMList.SIZE
                    autoExclusive: true
                }

                MenuItem
                {
                    text: i18n("Name")
                    checkable: true
                    checked: browserView.settings.sortBy === FB.FMList.LABEL
                    onTriggered: browserView.settings.sortBy = FB.FMList.LABEL
                    autoExclusive: true
                }

                MenuSeparator{}

                MenuItem
                {
                    id: groupAction
                    text: i18n("Group")
                    checkable: true
                    checked: browserView.settings.group
                    onTriggered:
                    {
                        browserView.settings.group = !browserView.settings.group
                    }
                }
            }
        ]

        FB.FileBrowser
        {
            id: browserView
            property real searchReveal: settings.searchBarVisible ? 1 : 0
            Behavior on searchReveal
            {
                enabled: Maui.Style.enableEffects
                NumberAnimation
                {
                    duration: Maui.Style.units.longDuration
                    easing.type: Easing.InOutQuad
                }
            }

            anchors.fill: parent
            headBar.visible: settings.searchBarVisible || searchReveal > 0
            headBar.height: headBar.implicitHeight * searchReveal
            headBar.opacity: searchReveal
            headBar.clip: true
            currentPath: FB.FM.homePath()
            settings.viewType : FB.FMList.LIST_VIEW
            headBar.leftPadding: 6
            headBar.rightPadding: 6
            headBar.forceCenterMiddleContent: false
            headBar.leftLayout.visible: browserView.isSearchView
            headBar.leftContent: ToolSeparator
            {
                visible: browserView.isSearchView
                height: Maui.Style.space.medium
                topPadding: 0
                bottomPadding: 0
            }
            headBar.rightLayout.visible: false
            headBar.rightLayout.width: 0
            floatingFooter: false
            listItemSize: 16
            clip: true
            background: Rectangle
            {
                color: Maui.Theme.backgroundColor
                radius: Maui.Style.radiusV
            }
            browser.background: Rectangle
            {
                color: Maui.Theme.backgroundColor
                radius: Maui.Style.radiusV
            }

            onCurrentPathChanged:
            {
                if(root.debugSidebarFlow)
                {
                    console.log("[nota-debug] sidebar current path changed", String(currentPath))
                }
            }

            onItemClicked: (index) =>
                           {
                               const item = currentFMModel.get(index)
                               if(root.debugSidebarFlow)
                               {
                                   console.log("[nota-debug] sidebar item clicked",
                                               "path=", String(item.path),
                                               "dir=", String(item.isdir),
                                               "browserDir=", String(currentPath))
                               }

                               if(Maui.Handy.singleClick)
                               {
                                   if(item.isdir == "true")
                                   {
                                       openFolder(item.path)
                                   }else
                                   {
                                       openFileFromSidebar(item.path)
                                   }
                               }
                           }

            onItemDoubleClicked: (index) =>
                                 {
                                     const item = currentFMModel.get(index)
                                     if(root.debugSidebarFlow)
                                     {
                                         console.log("[nota-debug] sidebar item double clicked",
                                                     "path=", String(item.path),
                                                     "dir=", String(item.isdir),
                                                     "browserDir=", String(currentPath))
                                     }

                                     if(!Maui.Handy.singleClick)
                                     {
                                         if(item.isdir == "true")
                                         {
                                             openFolder(item.path)
                                         }else
                                         {
                                             openFileFromSidebar(item.path)
                                         }
                                     }
                                 }

            onItemRightClicked: (index) =>
                                {
                                    const item = currentFMModel.get(index)

                                    if(root.debugSidebarFlow)
                                    {
                                        console.log("[nota-debug] sidebar item right clicked",
                                                    "path=", String(item.path),
                                                    "dir=", String(item.isdir),
                                                    "browserDir=", String(currentPath))
                                    }

                                    contextMenuIndex = index
                                    _itemContextMenu.show()
                                }
        }

        Maui.ContextualMenu
        {
            id: _itemContextMenu

            MenuItem
            {
                text: contextItemIsDir() ? i18n("Open Folder") : i18n("Open")
                icon.name: contextItemIsDir() ? "folder-open" : "document-open"
                enabled: !!currentContextItem()
                onTriggered: openContextItem()
            }

            MenuItem
            {
                text: i18n("Open in New Split")
                icon.name: "view-split-left-right"
                enabled: !!currentContextItem() && !contextItemIsDir() && currentTab.count <= 1 && settings.supportSplit
                visible: !contextItemIsDir()
                height: visible ? implicitHeight : 0
                onTriggered: currentTab.split(contextItemPath())
            }

            MenuSeparator
            {
                visible: !!currentContextItem()
                height: visible ? implicitHeight : 0
            }

            MenuItem
            {
                text: i18n("Show in Folder")
                icon.name: "folder-open"
                enabled: !!currentContextItem() && !Maui.Handy.isAndroid
                onTriggered: FB.FM.openLocation([contextItemPath()])
            }

            MenuItem
            {
                text: i18n("Copy Location")
                icon.name: "edit-copy"
                enabled: !!currentContextItem()
                onTriggered: Maui.Handy.copyToClipboard({"urls": [contextItemPath()]}, false)
            }
        }
    }
}
