// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

contract SimpleBank {
    // 状态变量
    address public owner;
    mapping(address => uint256) private balances;
    
    // 事件 - 用于日志记录和前端通知
    event Deposit(address indexed account, uint256 amount);
    event Withdrawal(address indexed account, uint256 amount);
    event Transfer(address indexed from, address indexed to, uint256 amount);
    
    // 修饰器 - 限制只有合约所有者可以调用
    modifier onlyOwner() {
        require(msg.sender == owner, "Only owner can call this function");
        _;
    }
    
    // 构造函数
    constructor() {
        owner = msg.sender;
    }
    
    // 存款函数 - payable表示可以接收ETH
    function deposit() public payable {
        require(msg.value > 0, "Deposit amount must be greater than 0");
        balances[msg.sender] += msg.value;
        emit Deposit(msg.sender, msg.value);
    }
    
    // 取款函数
    function withdraw(uint256 amount) public {
        require(balances[msg.sender] >= amount, "Insufficient balance");
        require(amount > 0, "Withdrawal amount must be greater than 0");
        
        balances[msg.sender] -= amount;
        payable(msg.sender).transfer(amount);
        emit Withdrawal(msg.sender, amount);
    }
    
    // 转账函数
    function transfer(address to, uint256 amount) public {
        require(balances[msg.sender] >= amount, "Insufficient balance");
        require(to != address(0), "Invalid recipient address");
        require(amount > 0, "Transfer amount must be greater than 0");
        
        balances[msg.sender] -= amount;
        balances[to] += amount;
        emit Transfer(msg.sender, to, amount);
    }
    
    // 查看余额
    function getBalance() public view returns (uint256) {
        return balances[msg.sender];
    }
    
    // 查看指定地址的余额（仅owner可调用）
    function getBalanceOf(address account) public view onlyOwner returns (uint256) {
        return balances[account];
    }
    
    // 获取合约总余额
    function getTotalBalance() public view returns (uint256) {
        return address(this).balance;
    }
    
    // 销毁合约并转移剩余ETH给owner（仅owner可调用）
    function destroy() public onlyOwner {
        selfdestruct(payable(owner));
    }
}