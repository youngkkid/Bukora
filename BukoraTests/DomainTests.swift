import XCTest
@testable import Bukora
final class DomainTests:XCTestCase {
 func testReferenceCalculation(){let p=PantryCalc(Record(name:"Lentils",numbers:[360,60,8]));XCTAssertEqual(p.portions,6);XCTAssertEqual(p.required(8),120);XCTAssertEqual(p.required(2),0);let q=PantryCalc(Record(name:"Tiny",numbers:[3.3,1.1,2]));XCTAssertEqual(q.portions,3);XCTAssertEqual(q.required(3),0);let shortage=PantryCalc(Record(name:"Stock",numbers:[120,60,8],tags:["4|Soup"]));XCTAssertEqual(shortage.overbooked,2)}
 @MainActor func testRoundTripEditDelete() throws {
 let url=URL.temporaryDirectory.appending(path:UUID().uuidString).appending(path:"store.json")
 let store=Studio(file:url);var record=Record(name:"First",numbers:recordFields.map{$0.initial});XCTAssertTrue(store.save(record));record.name="Second";XCTAssertTrue(store.save(record));store.mark(record.id)
 let read=Studio(file:url);XCTAssertEqual(read.ledger.entries.count,1);XCTAssertEqual(read.ledger.created,1);XCTAssertEqual(read.entry(record.id)?.name,"Second");XCTAssertEqual(read.entry(record.id)?.count,1);read.delete(record.id);XCTAssertTrue(Studio(file:url).ledger.entries.isEmpty);XCTAssertEqual(read.ledger.marked,1)
 }
 @MainActor func testCorruptStorePreserved() throws {let url=URL.temporaryDirectory.appending(path:UUID().uuidString);let corrupt=Data("broken".utf8);try corrupt.write(to:url);let store=Studio(file:url);XCTAssertNotNil(store.warning);XCTAssertFalse(store.save(Record(name:"x",numbers:[])));XCTAssertEqual(try Data(contentsOf:url),corrupt)}
}