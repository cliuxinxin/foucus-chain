import XCTest
import CoreData
@testable import FocusChain

class FocusChainTests: XCTestCase {
    var focusManager: FocusManager!
    var coldChainManager: ColdChainManager!
    var statsManager: StatsManager!
    var mockContext: NSManagedObjectContext!
    
    override func setUp() {
        super.setUp()
        
        // 创建内存数据库
        let persistenceController = PersistenceController(inMemory: true)
        mockContext = persistenceController.container.viewContext
        
        focusManager = FocusManager(context: mockContext)
        coldChainManager = ColdChainManager(context: mockContext)
        statsManager = StatsManager(context: mockContext)
    }
    
    override func tearDown() {
        focusManager = nil
        coldChainManager = nil
        statsManager = nil
        mockContext = nil
        super.tearDown()
    }
    
    // MARK: - 测试CTDP链式时延协议
    
    func testChainPressureCalculation() {
        // 测试压力等级计算
        XCTAssertEqual(FocusManager.ChainPressureLevel.from(chainNumber: 0), .none)
        XCTAssertEqual(FocusManager.ChainPressureLevel.from(chainNumber: 2), .low)
        XCTAssertEqual(FocusManager.ChainPressureLevel.from(chainNumber: 7), .medium)
        XCTAssertEqual(FocusManager.ChainPressureLevel.from(chainNumber: 15), .high)
        XCTAssertEqual(FocusManager.ChainPressureLevel.from(chainNumber: 50), .critical)
    }
    
    func testFocusSessionFlow() {
        // 测试专注会话流程
        XCTAssertEqual(focusManager.currentChain, 0)
        XCTAssertFalse(focusManager.isFocusing)
        
        // 开始专注
        focusManager.startFocusSession()
        XCTAssertTrue(focusManager.isFocusing)
        XCTAssertNotNil(focusManager.currentSession)
        
        // 完成专注
        focusManager.completeFocusSession()
        XCTAssertFalse(focusManager.isFocusing)
        XCTAssertEqual(focusManager.currentChain, 1)
    }
    
    func testChainBreakAndColdChain() {
        // 先建立一个链条
        focusManager.startFocusSession()
        focusManager.completeFocusSession()
        focusManager.startFocusSession()
        focusManager.completeFocusSession()
        
        XCTAssertEqual(focusManager.currentChain, 2)
        
        // 开始第三次并放弃
        focusManager.startFocusSession()
        focusManager.abandonFocusSession()
        
        // 链条应该清零
        XCTAssertEqual(focusManager.currentChain, 0)
        
        // 检查冷链状态
        let result = coldChainManager.checkColdChainRecovery()
        switch result {
        case .inProgress(let originalChain, _, _, _):
            XCTAssertEqual(originalChain, 2)
        default:
            XCTFail("应该有一个进行中的冷链")
        }
    }
    
    // MARK: - 测试下必为例判例机制
    
    func testExceptionRuleCreation() {
        let exceptionType = "接听电话"
        
        // 首次检查应该需要决策
        let initialResult = focusManager.checkAndHandleException(exceptionType: exceptionType)
        XCTAssertEqual(initialResult, .needsDecision)
        
        // 创建允许规则
        focusManager.createExceptionRule(exceptionType: exceptionType, isAllowed: true)
        
        // 再次检查应该自动允许
        let secondResult = focusManager.checkAndHandleException(exceptionType: exceptionType)
        XCTAssertEqual(secondResult, .allowed)
    }
    
    // MARK: - 测试统计系统
    
    func testStatsCalculation() {
        // 创建一些测试数据
        createTestSessions()
        
        statsManager.refreshStats()
        
        // 验证统计数据
        XCTAssertGreaterThan(statsManager.focusIndex, 0)
        XCTAssertGreaterThan(statsManager.weeklyStats.totalSessions, 0)
    }
    
    func testAchievementUnlocking() {
        let achievements = Achievement.getAllAchievements()
        let firstTimeAchievement = achievements.first { $0.title == "初出茅庐" }
        
        XCTAssertNotNil(firstTimeAchievement)
        XCTAssertFalse(firstTimeAchievement!.isUnlocked)
        
        // 完成一次专注
        focusManager.startFocusSession()
        focusManager.completeFocusSession()
        
        statsManager.refreshStats()
        
        // 检查成就是否解锁
        XCTAssertTrue(firstTimeAchievement!.isUnlocked)
    }
    
    // MARK: - 测试延迟启动
    
    func testDelayedStartScheduling() {
        let delayManager = DelayedStartManager(context: mockContext)
        let expectation = XCTestExpectation(description: "延迟启动通知")
        
        // 安排5分钟后启动
        delayManager.scheduleDelayedStart(delayMinutes: 5) {
            expectation.fulfill()
        }
        
        XCTAssertNotNil(delayManager.activeDelay)
        XCTAssertEqual(delayManager.activeDelay?.delayMinutes, 5)
        
        // 取消延迟
        delayManager.cancelCurrentDelay()
        XCTAssertNil(delayManager.activeDelay)
    }
    
    // MARK: - 辅助方法
    
    private func createTestSessions() {
        let calendar = Calendar.current
        let now = Date()
        
        // 创建过去一周的测试会话
        for dayOffset in 0..<7 {
            guard let date = calendar.date(byAdding: .day, value: -dayOffset, to: now) else { continue }
            
            let session = FocusSession(context: mockContext)
            session.id = UUID()
            session.startTime = date
            session.endTime = calendar.date(byAdding: .minute, value: 25, to: date)
            session.duration = 25 * 60
            session.status = "completed"
            session.chainNumber = Int32(dayOffset + 1)
        }
        
        try? mockContext.save()
    }
}

extension FocusManager.ExceptionHandlingResult: Equatable {
    public static func == (lhs: FocusManager.ExceptionHandlingResult, rhs: FocusManager.ExceptionHandlingResult) -> Bool {
        switch (lhs, rhs) {
        case (.allowed, .allowed), (.denied, .denied), (.needsDecision, .needsDecision):
            return true
        default:
            return false
        }
    }
}