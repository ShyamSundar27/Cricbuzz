//
//  LRUCache.swift
//  Cricbuzz
//
//  Created by shyam-15059 on 27/07/25.
//

import Foundation

class Weak<T: AnyObject> {
    weak var value: T?
    init (value: T) {
        self.value = value
    }
}

class ZNode<Value> {
    
    var value: Value
    var next: ZNode<Value>?
    weak var previous: ZNode<Value>?
    
    init(value: Value) {
        self.value = value
    }
}

class DoubleLinkedList<Value> {
    
    fileprivate var head: ZNode<Value>?
    fileprivate var tail: ZNode<Value>?
    
    var isEmpty: Bool {
        return (head == nil)
    }
    
    var first: ZNode<Value>? {
        return head
    }
    
    var last: ZNode<Value>? {
        return tail
    }
    
    var values: [Value] {
        var arr: [Value] = []
        var node = head
        while node != nil {
            arr.append(node!.value)
            node = node!.next
        }
        return arr
    }
    
    func insertAtTop(_ node: ZNode<Value>) {
        if head == nil {
            head = node
            tail = node
        } else {
            node.next = head
            head?.previous = node
            head = node
        }
    }
    
    func append(_ node: ZNode<Value>) {
        if head == nil {
            head = node
        } else {
            tail?.next = node
            node.previous = tail
        }
        tail = node
    }
    
    func removeNode(_ node: ZNode<Value>, comparator: (ZNode<Value>, ZNode<Value>) -> Bool = { $0 === $1 }) {
        var temp = head
        while temp != nil {
            let equal = comparator(node, temp!)
            if equal {
                if temp! === head! {
                    if head! === tail! {
                        head = nil
                        tail = nil
                    } else {
                        head = head?.next
                        head?.previous = nil
                    }
                } else if temp === tail! {
                    tail!.previous?.next = nil
                    tail = tail?.previous
                } else {
                    temp!.next?.previous = temp?.previous
                    temp!.previous?.next = temp?.next
                }
                break
            } else {
                temp = temp!.next
            }
        }
    }
    
    func removeLast() {
        tail = tail?.previous
        tail?.next?.previous = nil
        tail?.next = nil
        if tail == nil {
            head = nil
        }
    }
    
    func removeAll() {
        head = nil
        tail = nil
    }
    
    func moveNodeToTop(_ node: ZNode<Value>) {
        guard head != nil else {
            return
        }
        
        guard head !== node else {
            return
        }
        
        if node === tail {
            tail = node.previous
        }
        node.next?.previous = node.previous
        node.previous?.next = node.next
        node.next = head
        node.previous = nil
        head?.previous = node
        head = node
    }
}

public final class LRUCache<Key: Hashable, Value>: CustomStringConvertible, CustomDebugStringConvertible {
    
    var capacity = 5
    
    var values: [Value] {
        return list.values
    }
    
    public var description: String {
        return "LRUCache: \(values)"
    }
    
    public var debugDescription: String {
        return description
    }
    
    private var dict: [Key: Weak<ZNode<Value>>] = [:]
    private let list = DoubleLinkedList<Value>()
    private var currentCount = 0
    
    private let queue = DispatchQueue(label: "LRUCacheQueue")
    
    init(capacity: Int) {
        self.capacity = capacity
    }
    
    subscript(key: Key) -> Value? {
        set {
            queue.sync {
                if let oldNode = dict[key], let oldNodeValue = oldNode.value {
                    list.moveNodeToTop(oldNodeValue)
                    if let value = newValue {
                        oldNodeValue.value = value
                    } else {
                        list.removeNode(oldNodeValue)
                        dict[key] = nil
                        currentCount -= 1
                    }
                } else {
                    if let value = newValue {
                        let node = ZNode(value: value)
                        dict[key] = Weak(value: node)
                        list.insertAtTop(node)
                        if currentCount == capacity {
                            list.removeLast()
                        } else {
                            currentCount += 1
                        }
                    }
                }
            }
        }
        
        get {
            var value: Value?
            queue.sync {
                if let node = dict[key], let nodeValue = node.value {
                    list.moveNodeToTop(nodeValue)
                    value = nodeValue.value
                    //                    return node.value
                } else {
                    value = nil
                }
            }
            return value
        }
    }
    
    func removeAll() {
        queue.sync {
            currentCount = 0
            dict = [:]
            list.removeAll()
        }
    }
    
    func isEmpty() -> Bool {
        return list.isEmpty
    }
}
