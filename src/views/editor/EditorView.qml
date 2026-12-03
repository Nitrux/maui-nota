import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

import org.mauikit.controls as Maui
import org.mauikit.filebrowsing as FB
import org.mauikit.texteditor as TE

Pane
{
    id: control

    readonly property alias count: _tabView.count

    readonly property alias currentTab : _tabView.currentItem
    readonly property TE.CodeEditor currentEditor: currentTab ? currentTab.currentItem.editor : null

    readonly property alias listView: _tabView
    readonly property alias model : _tabView.contentModel
    readonly property alias tabView : _tabView
    readonly property bool compactToolbarLayout: !root.isWide
    property bool restoringSession: false

    padding: 0
    background: null

    contentItem: Item
    {
        clip: true

        Maui.TabView
        {
            id: _tabView

            anchors.fill: parent
            anchors.bottomMargin: _bottomToolBar.visible ? _bottomToolBar.height + _bottomToolBar.anchors.bottomMargin + _bottomToolBar.topPadding : 0
            clip: true

            Maui.Controls.showCSD: true

            altTabBar: false
            tabBarMargins: Maui.Style.contentMargins
            showDefaultMenuEntries: false

            background: null

            onCurrentIndexChanged: persistSession()

            Connections
            {
                target: _tabView.holder
                function onContentDropped(drop)
                {
                    if(drop.urls)
                    {
                        for(var url of drop.urls)
                            control.openTab(url)
                    }
                }
            }

            tabBar.visible: !compactToolbarLayout
            tabBar.showNewTabButton: false
            tabBar.topPadding: Maui.Style.defaultPadding
            tabBar.bottomPadding: Maui.Style.defaultPadding
            tabBar.implicitHeight: Math.max(
                tabBar.count > 0 && tabBar.itemAt(0) ? tabBar.itemAt(0).implicitHeight : 0,
                Maui.Style.rowHeightAlt,
                Maui.Style.rowHeight,
                Maui.Style.iconSize + Maui.Style.defaultPadding * 2
            ) + tabBar.topPadding + tabBar.bottomPadding
            tabBar.leftContent: [
                Loader
                {
                    active: settings.enableSidebar && !compactToolbarLayout
                    visible: active
                    asynchronous: true

                    sourceComponent: ToolButton
                    {
                        id: _sidebarToggleButton
                        property bool sidebarOpen: _sideBarView.sideBar.visible

                        icon.name: sidebarOpen ? "sidebar-collapse" : "sidebar-expand"
                        onClicked: _sideBarView.sideBar.toggle()

                        display: isWide ? ToolButton.TextBesideIcon : ToolButton.IconOnly

                        checked: sidebarOpen

                        Connections
                        {
                            target: _sideBarView.sideBar
                            function onOpened() { _sidebarToggleButton.sidebarOpen = true }
                            function onClosed() { _sidebarToggleButton.sidebarOpen = false }
                        }

                        ToolTip.delay: 1000
                        ToolTip.timeout: 5000
                        ToolTip.visible: hovered
                        ToolTip.text: i18n("Toggle Side Bar")
                    }
                },

                ToolSeparator
                {
                    height: Maui.Style.space.medium
                    visible: settings.enableSidebar && !compactToolbarLayout
                    topPadding: 0
                    bottomPadding: 0
                },

                ToolButton
                {
                    action: newFileAction
                    display: ToolButton.IconOnly
                    visible: !compactToolbarLayout
                },

                ToolButton
                {
                    action: openFileAction
                    display: ToolButton.IconOnly
                    visible: !compactToolbarLayout
                },

                ToolSeparator
                {
                    height: Maui.Style.space.medium
                    visible: !compactToolbarLayout && !!currentEditor
                    bottomPadding: 0
                    topPadding: 0
                },

                ToolButton
                {
                    action: undoAction
                    display: ToolButton.IconOnly
                    visible: !compactToolbarLayout && !!currentEditor
                },

                ToolButton
                {
                    action: redoAction
                    display: ToolButton.IconOnly
                    visible: !compactToolbarLayout && !!currentEditor
                },

                ToolButton
                {
                    action: saveAction
                    display: ToolButton.IconOnly
                    visible: !compactToolbarLayout && !!currentEditor
                },

                ToolButton
                {
                    action: saveAsAction
                    display: ToolButton.IconOnly
                    visible: !compactToolbarLayout && !!currentEditor
                },

                ToolSeparator
                {
                    height: Maui.Style.space.medium
                    visible: !compactToolbarLayout && !!currentEditor
                    bottomPadding: 0
                    topPadding: 0
                },

                Loader
                {
                    active: !compactToolbarLayout && _tabView.count > 1
                    visible: active
                    asynchronous: true
                    sourceComponent: _tabsCounterButtonComponent
                },

                ToolSeparator
                {
                    height: Maui.Style.space.medium
                    visible: !compactToolbarLayout && _tabView.count > 1
                    topPadding: 0
                    bottomPadding: 0
                }
            ]

            tabBar.rightContent: [
                ToolSeparator
                {
                    height: Maui.Style.space.medium
                    visible: !compactToolbarLayout
                    bottomPadding: 0
                    topPadding: 0
                },

                Loader
                {
                    active: compactToolbarLayout && _tabView.count > 1
                    visible: active
                    asynchronous: true
                    sourceComponent: _tabsCounterButtonComponent
                },

                ToolSeparator
                {
                    height: Maui.Style.space.medium
                    visible: compactToolbarLayout && _tabView.count > 1
                    topPadding: 0
                    bottomPadding: 0
                },

                Loader
                {
                    active: !compactToolbarLayout
                    visible: active
                    asynchronous: true
                    sourceComponent: _overflowMenuButtonComponent
                }
            ]

            tabViewButton: Maui.TabButton
            {
                id:  _tabButton
                property Item tabView: _tabView
                // Keep a stable fallback index from the Repeater context.
                property int delegateIndex: (typeof index != "undefined" && index >= 0) ? index : -1
                readonly property int mindex:
                    ((typeof _tabButton.TabBar.index !== "undefined" && _tabButton.TabBar.index >= 0)
                        ? _tabButton.TabBar.index
                        : (_tabButton.delegateIndex >= 0
                            ? _tabButton.delegateIndex
                            : ((typeof index !== "undefined" && index >= 0) ? index : -1)))
                // Force reevaluation of model-derived bindings after tab moves.
                readonly property int _modelPulse: _tabButton.tabView ? (_tabButton.tabView.currentIndex + _tabButton.tabView.count) : 0
                readonly property var _tabMenuActions:
                {
                    const actions = []
                    if (_tabButton.mindex > 0)
                        actions.push(_moveTabLeftAction)
                    if (_tabButton.mindex >= 0 && _tabButton.mindex < (_tabButton.tabView.count - 1))
                        actions.push(_moveTabRightAction)
                    return actions
                }
                readonly property var tabInfo:
                {
                    const _pulse = _tabButton._modelPulse
                    const item = tabView && tabView.contentModel && mindex >= 0 ? tabView.contentModel.get(mindex) : null
                    return item ? item.Maui.Controls : ({})
                }

                autoExclusive: true
                width: tabView.mobile ? tabView.width : Math.max(160, Math.min(260, implicitWidth))
                checked: mindex === tabView.currentIndex
                text: tabInfo.title || ""
                icon.name: tabInfo.iconName || ""
                Maui.Controls.badgeText: tabInfo.badgeText || ""
                Maui.Controls.status: tabInfo.status !== undefined ? tabInfo.status : Maui.Controls.Normal

                onClicked:
                {
                    _tabView.setCurrentIndex(_tabButton.mindex)
                    _tabView.currentItem.forceActiveFocus()
                }

                onRightClicked:
                {
                    if (_tabButton._tabMenuActions.length > 0)
                    {
                        _tabMenu.show()
                    }
                }

                onCloseClicked:
                {
                    _tabView.closeTabClicked(_tabButton.mindex)
                }

                Action
                {
                    id: _moveTabLeftAction
                    text: i18n("Move Left")
                    icon.name: "go-previous"
                    onTriggered:
                    {
                        const from = _tabButton.mindex
                        if (from > 0)
                            _tabView.moveTab(from, from - 1)
                    }
                }

                Action
                {
                    id: _moveTabRightAction
                    text: i18n("Move Right")
                    icon.name: "go-next"
                    onTriggered:
                    {
                        const from = _tabButton.mindex
                        if (from >= 0 && from < (_tabView.count - 1))
                            _tabView.moveTab(from, from + 1)
                    }
                }

                Maui.ContextualMenu
                {
                    id: _tabMenu

                    Repeater
                    {
                        model: _tabButton._tabMenuActions
                        delegate: MenuItem
                        {
                            action: modelData
                        }
                    }
                }
            }

            onNewTabClicked: control.openTab("")
            onCloseTabClicked: (index) => requestCloseTab(index)
        }

        Maui.Holder
        {
            z: 1
            anchors.fill: parent
            visible: _tabView.count === 0
            emoji: "document-new"
            title: i18n("Start Writing")
            body: i18n("Create or open a text file.")
        }

        Maui.ToolBar
        {
            id: _bottomToolBar
            z: 2
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.bottom: parent.bottom
            anchors.leftMargin: Maui.Style.contentMargins
            anchors.rightMargin: Maui.Style.contentMargins
            anchors.bottomMargin: Maui.Style.contentMargins
            visible: compactToolbarLayout
            position: ToolBar.Footer
            preferredHeight: Maui.Style.rowHeight
            topPadding: Maui.Style.space.small
            bottomPadding: Maui.Style.space.small
            forceCenterMiddleContent: false
            background: Rectangle
            {
                color: Maui.Theme.backgroundColor
                radius: Maui.Style.radiusV
                border.color: Maui.Theme.alternateBackgroundColor
            }

            leftContent: [
                ToolButton
                {
                    id: _footerSidebarToggleButton
                    property bool sidebarOpen: _sideBarView.sideBar.visible

                    icon.name: sidebarOpen ? "sidebar-collapse" : "sidebar-expand"
                    onClicked: _sideBarView.sideBar.toggle()
                    visible: settings.enableSidebar
                    checked: sidebarOpen

                    Connections
                    {
                        target: _sideBarView.sideBar
                        function onOpened() { _footerSidebarToggleButton.sidebarOpen = true }
                        function onClosed() { _footerSidebarToggleButton.sidebarOpen = false }
                    }

                    ToolTip.delay: 1000
                    ToolTip.timeout: 5000
                    ToolTip.visible: hovered
                    ToolTip.text: i18n("Toggle Side Bar")
                },

                ToolSeparator
                {
                    height: Maui.Style.space.medium
                    visible: settings.enableSidebar
                    topPadding: 0
                    bottomPadding: 0
                },

                ToolButton
                {
                    action: newFileAction
                    display: ToolButton.IconOnly
                },

                ToolButton
                {
                    action: openFileAction
                    display: ToolButton.IconOnly
                },

                ToolButton
                {
                    action: saveAction
                    display: ToolButton.IconOnly
                    visible: !!currentEditor
                },

                ToolButton
                {
                    action: saveAsAction
                    display: ToolButton.IconOnly
                    visible: !!currentEditor
                }
            ]

            rightContent: [
                Loader
                {
                    asynchronous: true
                    active: _tabView.count > 1
                    visible: active
                    Layout.minimumHeight: Maui.Style.rowHeight
                    Layout.maximumHeight: Maui.Style.rowHeight
                    Layout.preferredHeight: Maui.Style.rowHeight
                    Layout.alignment: Qt.AlignVCenter
                    sourceComponent: _tabOverviewButtonComponent
                },

                ToolSeparator
                {
                    height: Maui.Style.space.medium
                    visible: _tabView.count > 1
                    topPadding: 0
                    bottomPadding: 0
                },

                Loader
                {
                    asynchronous: true
                    Layout.alignment: Qt.AlignVCenter
                    sourceComponent: _overflowMenuButtonComponent
                }
            ]
        }
    }

    Component
    {
        id: _tabOverviewButtonComponent

        ToolButton
        {
            display: ToolButton.IconOnly
            onClicked: _tabView.openOverview()
            Layout.alignment: Qt.AlignVCenter
            height: Maui.Style.rowHeight
            leftPadding: Maui.Style.space.small
            rightPadding: Maui.Style.space.small
            topPadding: 0
            bottomPadding: 0

            contentItem: RowLayout
            {
                spacing: Maui.Style.space.small

                Maui.Icon
                {
                    Layout.alignment: Qt.AlignVCenter
                    Layout.preferredWidth: Maui.Style.iconSizes.small
                    Layout.preferredHeight: Maui.Style.iconSizes.small
                    source: "view-grid"
                    color: Maui.Theme.textColor
                }

                ToolButton
                {
                    Layout.alignment: Qt.AlignVCenter
                    text: _tabView.count
                    display: ToolButton.TextOnly
                    font.bold: true
                    font.pointSize: Maui.Style.fontSizes.small
                    ToolTip.visible: false
                    onClicked: {}

                    background: Rectangle
                    {
                        color: Maui.Theme.alternateBackgroundColor
                        radius: Maui.Style.radiusV
                    }
                }
            }

            ToolTip.delay: 1000
            ToolTip.timeout: 5000
            ToolTip.visible: hovered
            ToolTip.text: i18n("Show Tabs")
        }
    }

    Component
    {
        id: _tabsCounterButtonComponent

        ToolButton
        {
            text: _tabView.count
            font.bold: true
            font.pointSize: Maui.Style.fontSizes.small
            background: Rectangle
            {
                color: Maui.Theme.alternateBackgroundColor
                radius: Maui.Style.radiusV
            }
        }
    }

    Component
    {
        id: _overflowMenuButtonComponent

        Maui.ToolButtonMenu
        {
            icon.name: "overflow-menu"

            MenuItem { action: openRecentFileAction }

            MenuItem
            {
                action: toggleSidebarAction
                visible: compactToolbarLayout && settings.enableSidebar
                height: visible ? implicitHeight : -Maui.Style.defaultSpacing
            }

            MenuSeparator
            {
                visible: compactToolbarLayout && !!currentEditor
                height: visible ? implicitHeight : -Maui.Style.defaultSpacing
            }

            MenuItem
            {
                action: undoAction
                visible: compactToolbarLayout && !!currentEditor
                height: visible ? implicitHeight : -Maui.Style.defaultSpacing
            }

            MenuItem
            {
                action: redoAction
                visible: compactToolbarLayout && !!currentEditor
                height: visible ? implicitHeight : -Maui.Style.defaultSpacing
            }

            MenuSeparator
            {
                visible: !!currentEditor
                height: visible ? implicitHeight : -Maui.Style.defaultSpacing
            }

            MenuItem
            {
                action: findAction
                visible: !!currentEditor
                height: visible ? implicitHeight : -Maui.Style.defaultSpacing
            }

            MenuItem
            {
                action: goToLineAction
                visible: !!currentEditor
                height: visible ? implicitHeight : -Maui.Style.defaultSpacing
            }

            MenuItem
            {
                action: toggleSplitViewAction
                visible: !!currentEditor
                height: visible ? implicitHeight : -Maui.Style.defaultSpacing
            }

            MenuSeparator
            {
                visible: !!currentEditor
                height: visible ? implicitHeight : -Maui.Style.defaultSpacing
            }

            MenuItem
            {
                action: toggleDocumentStatsAction
                visible: !!currentEditor
                height: visible ? implicitHeight : -Maui.Style.defaultSpacing
            }

            MenuSeparator
            {
                visible: !!currentEditor
                height: visible ? implicitHeight : -Maui.Style.defaultSpacing
            }

            MenuItem
            {
                text: i18n("Shortcuts")
                icon.name: "configure-shortcuts"
                onTriggered: openShortcutsDialog()
            }

            MenuItem
            {
                text: i18n("Settings")
                icon.name: "settings-configure"
                onTriggered: openSettingsDialog()
            }

            MenuItem
            {
                text: i18n("About")
                icon.name: "documentinfo"
                onTriggered: Maui.App.aboutDialog()
            }
        }
    }

    Component
    {
        id: _editorLayoutComponent
        EditorLayout {}
    }

    Component
    {
        id: _goToLineDialogComponent

        Maui.InputDialog
        {
            id: _goToLineDialog
            Binding
            {
                target: _goToLineDialog.footer.contentItem
                property: "layoutDirection"
                value: Qt.RightToLeft
            }
            padding: 0
            spacing: Maui.Style.space.small
            width: parent ? Math.min(implicitWidth, parent.width - leftMargin - rightMargin) : implicitWidth
            height: parent ? Math.min(implicitHeight, parent.height - topMargin - bottomMargin) : implicitHeight
            Binding
            {
                target: _goToLineDialog.contentItem
                property: "rightPadding"
                value: Maui.Style.contentMargins + _goToLineDialog.contentItem.effectiveScrollBarWidth
            }
            Binding
            {
                target: _goToLineDialog.footer
                property: "padding"
                value: Maui.Style.contentMargins
            }
            title: i18n("Go to Line")
            Binding
            {
                target: _goToLineDialog.textEntry.Maui.Controls
                property: "title"
                value: i18n("Line number")
            }
            Binding
            {
                target: _goToLineDialog.textEntry.Maui.Controls
                property: "subtitle"
                value: currentEditor ? i18n("Enter a line number from 1 to %1.", currentEditor.body.lineCount) : ""
            }
            Binding
            {
                target: _goToLineDialog.textEntry.Maui.Controls
                property: "status"
                value: _goToLineDialog.textEntry.acceptableInput ? Maui.Controls.Normal : Maui.Controls.Negative
            }
            textEntry.inputMethodHints: Qt.ImhDigitsOnly
            textEntry.validator: IntValidator
            {
                bottom: 1
                top: currentEditor ? currentEditor.body.lineCount : 1
            }
            Component.onCompleted:
            {
                const goButton = standardButton(Dialog.Ok)
                goButton.text = i18n("Go")
                goButton.enabled = Qt.binding(() => !!currentEditor && textEntry.acceptableInput)
            }
            textEntry.text: currentEditor ? currentEditor.document.currentLineIndex + 1 : ""
            textEntry.placeholderText: i18n("e.g. 42")
            onFinished: currentEditor.goToLine(text)
            onClosed: destroy()
        }
    }

    readonly property Action openFileAction: Action
    {
        icon.name: "document-open"
        text: i18n("Open Files")
        onTriggered: openFileDialog()
    }

    readonly property Action openRecentFileAction: Action
    {
        icon.name: "folder-recent"
        text: i18n("Recent Files")
        onTriggered: openRecentFilesDialog()
    }

    readonly property Action newFileAction: Action
    {
        icon.name: "document-new"
        text: i18n("New")
        onTriggered: editorView.openTab("")
    }

    readonly property Action toggleSidebarAction: Action
    {
        property bool sidebarOpen: _sideBarView.sideBar.visible

        icon.name: sidebarOpen ? "sidebar-collapse" : "sidebar-expand"
        text: sidebarOpen ? i18n("Hide Side Bar") : i18n("Show Side Bar")
        enabled: settings.enableSidebar
        checkable: true
        checked: sidebarOpen
        onTriggered: _sideBarView.sideBar.toggle()
    }

    Connections
    {
        target: _sideBarView.sideBar
        function onOpened() { control.toggleSidebarAction.sidebarOpen = true }
        function onClosed() { control.toggleSidebarAction.sidebarOpen = false }
    }

    readonly property Action undoAction: Action
    {
        icon.name: "edit-undo"
        text: i18n("Undo")
        enabled: !!currentEditor && currentEditor.body.canUndo
        onTriggered: currentEditor.body.undo()
    }

    readonly property Action redoAction: Action
    {
        icon.name: "edit-redo"
        text: i18n("Redo")
        enabled: !!currentEditor && currentEditor.body.canRedo
        onTriggered: currentEditor.body.redo()
    }

    readonly property Action saveAction: Action
    {
        icon.name: "document-save"
        text: i18n("Save")
        enabled: !!currentEditor && currentEditor.document.modified
        onTriggered: saveFile(currentEditor.fileUrl, currentEditor)
    }

    readonly property Action saveAsAction: Action
    {
        icon.name: "document-save-as"
        text: i18n("Save As")
        enabled: !!currentEditor
        onTriggered: saveFile("", currentEditor)
    }

    readonly property Action findAction: Action
    {
        icon.name: "edit-find"
        text: i18n("Find and Replace")
        enabled: !!currentEditor
        onTriggered: currentEditor.showFindBar = !currentEditor.showFindBar
    }

    readonly property Action goToLineAction: Action
    {
        icon.name: "go-jump"
        text: i18n("Go to Line")
        enabled: !!currentEditor
        onTriggered: openGoToLineDialog()
    }

    readonly property Action toggleSplitViewAction: Action
    {
        text: i18n("Split View")
        icon.name: root.currentTab && root.currentTab.orientation === Qt.Horizontal ? "view-split-left-right" : "view-split-top-bottom"
        enabled: settings.supportSplit && !!root.currentTab
        checkable: true
        checked: root.currentTab && root.currentTab.count === 2
        onTriggered: toggleSplitView()
    }

    readonly property Action toggleDocumentStatsAction: Action
    {
        text: i18n("Document Stats")
        icon.name: "document-edit"
        enabled: !!currentEditor
        checkable: true
        checked: settings.showWordCount
        onTriggered: settings.showWordCount = !settings.showWordCount
    }

    function unsavedTabSplits(index) //which split indexes are unsaved
    {
        var indexes = []
        const tab =  control.model.get(index)
        for(var i = 0; i < tab.count; i++)
        {
            if(tab.model.get(i).editor.document.modified)
            {
                indexes.push(i)
            }
        }
        return indexes
    }

    function tabHasUnsavedFiles(index) //if a tab has at least one unsaved file in a split
    {
        return unsavedTabSplits(index).length
    }

    function fileIndex(path) //find the [tab, split] index for a path
    {
        if(path.length === 0)
        {
            return [-1, -1]
        }

        for(var i = 0; i < control.count; i++)
        {
            const tab =  control.model.get(i)
            for(var j = 0; j < tab.count; j++)
            {
                const doc = tab.model.get(j)
                if(doc.fileUrl.toString() === path)
                {
                    return [i, j]
                }
            }
        }
        return [-1,-1]
    }

    function openTab(path, options)
    {
        options = options || {}

        if(root.debugSidebarFlow)
        {
            console.log("[nota-debug] openTab request",
                        "path=", String(path),
                        "keepRecentView=", !!options.keepRecentView,
                        "skipHistory=", !!options.skipHistory,
                        "skipPersist=", !!options.skipPersist,
                        "currentTabCount=", count,
                        "stackDepth=", _stackView.depth)
        }

        const index = fileIndex(path)

        if(index[0] >= 0)
        {
            if(root.debugSidebarFlow)
            {
                console.log("[nota-debug] openTab focusing existing file", String(path), "tab=", index[0], "split=", index[1])
            }

            _tabView.currentIndex = index[0]
            currentTab.currentIndex = index[1]
            persistSession()
            return
        }

        const scratchSplitIndex = reusableScratchSplitIndex(path)
        if(scratchSplitIndex >= 0)
        {
            if(root.debugSidebarFlow)
            {
                console.log("[nota-debug] openTab reusing scratch tab", String(path))
            }

            currentTab.currentIndex = scratchSplitIndex
            currentEditor.fileUrl = path
            currentEditor.forceActiveFocus()

            if(_stackView.depth === 2 && !options.keepRecentView)
            {
                _stackView.pop()
            }

            return
        }

        const tabProps = options.tabProps || {"path": path}
        if(root.debugSidebarFlow)
        {
            console.log("[nota-debug] openTab creating tab", JSON.stringify(tabProps))
        }
        _tabView.addTab(_editorLayoutComponent, tabProps)

        if(path && !options.skipHistory)
            historyList.append(path)

        if(_stackView.depth === 2 && !options.keepRecentView)
        {
            _stackView.pop()
        }

        if(!options.skipPersist)
            persistSession()
    }

    function closeTab(index) //no questions asked
    {
        _tabView.closeTab(index)
        persistSession()
    }

    function requestCloseTab(index)
    {
        if(index < 0 || index >= control.count)
            return

        if(tabHasUnsavedFiles(index))
        {
            _closeDialog.callback = function () { closeTab(index) }
            _closeDialog.open()
            return
        }

        closeTab(index)
    }

    function reusableScratchSplitIndex(path)
    {
        if(!path || path.length === 0 || !currentEditor || !currentTab)
            return -1

        for(var offset = 0; offset < currentTab.count; offset++)
        {
            const index = (currentTab.currentIndex + offset) % currentTab.count
            const editor = currentTab.model.get(index).editor
            if(String(editor.fileUrl).length === 0
                    && !editor.document.modified
                    && editor.body.length === 0)
                return index
        }

        return -1
    }

    function saveFile(path, item)
    {
        if(!item)
            return

        if (path && FB.FM.fileExists(path))
        {
            item.document.saveAs(path)
        } else
        {
            var props = ({'mode' : FB.FileDialog.Save,
                             'singleSelection' : true,
                             'suggestedFileName' : FB.FM.getFileInfo(item.fileUrl).label,
                             'callback' : function (paths)
                             {
                                 item.document.saveAs(paths[0])
                                 historyList.append(paths[0])
                                 persistSession()
                             }})

            var dialog = _fileDialogComponent.createObject(root, props)
            dialog.open()
        }
    }

    function isUrlOpen(url : string) : bool
    {
        return fileIndex(url)[0] >= 0;
    }

    function openGoToLineDialog()
    {
        if(!currentEditor)
            return

        const dialog = _goToLineDialogComponent.createObject(root)
        dialog.open()
    }

    function toggleSplitView()
    {
        if(!currentTab || !settings.supportSplit)
            return

        if(currentTab.count === 2)
        {
            currentTab.pop()
            return
        }

        currentTab.split("")
    }

    function closeCurrentTab()
    {
        requestCloseTab(_tabView.currentIndex)
    }

    function sessionState()
    {
        const state = {
            currentTabIndex: Math.max(0, _tabView.currentIndex),
            tabs: []
        }

        for(var i = 0; i < control.count; i++)
        {
            const tab = control.model.get(i)
            const tabState = tab.sessionState()

            if(tabState)
                state.tabs.push(tabState)
        }

        if(state.tabs.length === 0)
            return null

        state.currentTabIndex = Math.min(state.currentTabIndex, state.tabs.length - 1)
        return state
    }

    function persistSession()
    {
        if(restoringSession)
            return

        const state = sessionState()
        settings.sessionState = state ? JSON.stringify(state) : ""
    }

    function restoreSession()
    {
        if(!settings.sessionState || settings.sessionState.length === 0)
            return false

        let state = null

        try
        {
            state = JSON.parse(settings.sessionState)
        } catch (error)
        {
            console.warn("Failed to parse session state", error)
            settings.sessionState = ""
            return false
        }

        if(!state || !state.tabs || state.tabs.length === 0)
            return false

        restoringSession = true

        for(const tabState of state.tabs)
        {
            if(!tabState.paths || tabState.paths.length === 0)
                continue

            openTab(tabState.paths[0], {
                skipHistory: true,
                skipPersist: true,
                keepRecentView: true,
                tabProps: {
                    paths: tabState.paths,
                    restoredCurrentIndex: tabState.currentIndex || 0
                }
            })
        }

        restoringSession = false

        if(control.count === 0)
            return false

        _tabView.currentIndex = Math.min(state.currentTabIndex || 0, control.count - 1)
        persistSession()
        return true
    }
}
