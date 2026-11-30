//
//  main.swift
//  Factory
//
//  Created by liyang on 2024/7/11.
//

import Foundation


private func createPodLib() {
    let fromPath = "/Users/liyang/Desktop/Program/Unbing/SourceTree/Github/iOSTemplate/15.4/PodLib/"
//    let toPath = "/Users/liyang/Desktop/Program/Unbing/SourceTree/Pods/WH/IAP/"
    let toPath = "/Users/liyang/Desktop/Program/Unbing/SourceTree/Pods/WH/SwiftyCompressor/"
    //let toPath = "/Users/liyang/Desktop/Program/2026/04/MomSHU/"
    Finder.cloneProject(fromPath: fromPath, toPath: toPath)
}

private func createProject() {
    let fromPath = "/Users/liyang/Desktop/Program/Unbing/SourceTree/Github/iOSTemplate/15.4/PROject/"
//    let toPath = "/Users/liyang/Desktop/Program/Unbing/SourceTree/Project/IssuedExample/"
    let toPath = "/Users/liyang/Desktop/Program/2026/06/NoFree/"
    Finder.cloneProject(fromPath: fromPath, toPath: toPath)
}
private func createDemo() {
    let fromPath = "/Users/liyang/Desktop/Program/Unbing/SourceTree/Github/iOSTemplate/15.4/Demo/"
    let toPath = "/Users/liyang/Desktop/Program/2026/06/Keyboard/"
    Finder.cloneProject(fromPath: fromPath, toPath: toPath)
}
private func createProject16_4() {
    let fromPath = "/Users/liyang/Desktop/Program/Unbing/SourceTree/Github/iOSTemplate/16.4/AIPROject/"
    let toPath = "/Users/liyang/Desktop/Program/2026/05/HelloExample/"
    Finder.cloneProject(fromPath: fromPath, toPath: toPath)
}
private func createProject16_4UIKit() {
    let fromPath = "/Users/liyang/Desktop/Program/Unbing/SourceTree/Github/iOSTemplate/16.4/UIKitProject/"
//    let toPath = "/Users/liyang/Desktop/Program/2026/06/NewProject/"
//    let toPath = "/Users/liyang/Desktop/Program/Unbing/SourceTree/Project/Translate/Chatslate/"
    let toPath = "/Users/liyang/Desktop/Program/Unbing/SourceTree/Project/Clean/Foldo/"
    Finder.cloneProject(fromPath: fromPath, toPath: toPath)
}
private func createProject16_4_swiftUI() {
    let fromPath = "/Users/liyang/Desktop/Program/Unbing/SourceTree/Github/iOSTemplate/16.4/SUIProject/"
//    let toPath = "/Users/liyang/Desktop/Program/2026/05/HelloExample/"
    let toPath = "/Users/liyang/Desktop/Program/Unbing/SourceTree/Project/TidyGuru/"
    Finder.cloneProject(fromPath: fromPath, toPath: toPath)
}
private func create16_4Demo() {
    let fromPath = "/Users/liyang/Desktop/Program/Unbing/SourceTree/Github/iOSTemplate/16.4/UIKitDemo/"
    let toPath = "/Users/liyang/Desktop/Program/2026/06/UbKeyboard/"
    Finder.cloneProject(fromPath: fromPath, toPath: toPath)
}

//createDemo()
//createPodLib()
//createProject()
//createProject16_4()
//createProject16_4_swiftUI()
//create16_4Demo()
createProject16_4UIKit()
//Process.runPodInstall(at: toPath)


