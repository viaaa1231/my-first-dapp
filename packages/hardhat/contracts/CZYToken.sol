// SPDX-License-Identifier: MIT
pragma solidity >=0.6.10 <0.8.20;

// CZYToken：符合ERC-20标准，支持转账、授权、铸造
contract CZYToken {
    // 代币核心属性（私有，通过接口暴露）
    string private _tokenName;
    string private _tokenSymbol;
    uint8 private _tokenDecimals;
    uint256 private _totalTokenSupply;

    // 账户信息结构体：余额 + 授权记录
    struct AccountInfo {
        uint256 balance;          // 账户余额
        mapping(address => uint256) allowed; // 授权额度（地址→额度）
    }

    // 地址→账户信息映射
    mapping(address => AccountInfo) private _userAccounts;

    // ERC-20标准事件：转账、授权记录
    event Transfer(address indexed from, address indexed to, uint256 value);
    event Approval(address indexed owner, address indexed spender, uint256 value);

    // 修饰符：校验地址非零
    modifier validAddr(address addr) {
        require(addr != address(0), "CZYToken: invalid zero address");
        _;
    }

    // 修饰符：校验余额充足
    modifier sufficientBal(address addr, uint256 amount) {
        require(_userAccounts[addr].balance >= amount, "CZYToken: insufficient balance");        _;
    }

    // 构造函数：初始化代币，向部署者分配100万枚（18位精度）
    constructor(string memory name_, string memory symbol_) public {
        _tokenName = name_;
        _tokenSymbol = symbol_;
        _tokenDecimals = 18;
        _totalTokenSupply = 1000000 * 10 ** uint256(_tokenDecimals);
        _userAccounts[msg.sender].balance = _totalTokenSupply;
        emit Transfer(address(0), msg.sender, _totalTokenSupply);
    }

    // 获取代币名称
    function name() public view returns (string memory) {
        return _tokenName;
    }

    // 获取代币符号
    function symbol() public view returns (string memory) {
        return _tokenSymbol;
    }

    // 获取代币精度（18位）
    function decimals() public view returns (uint8) {
        return _tokenDecimals;
    }

    // 获取总发行量
    function totalSupply() public view returns (uint256) {
        return _totalTokenSupply;
    }

    // 查询指定地址余额
    function balanceOf(address account) public view validAddr(account) returns (uint256) {
        return _userAccounts[account].balance;
    }

    // 直接转账：调用者→接收者
    function transfer(address recipient, uint256 amount) 
        public 
        validAddr(recipient) 
        sufficientBal(msg.sender, amount) 
        returns (bool) 
    {
        _userAccounts[msg.sender].balance -= amount;
        _userAccounts[recipient].balance += amount;
        emit Transfer(msg.sender, recipient, amount);
        return true;
    }

    // 授权第三方使用代币
    function approve(address spender, uint256 amount) 
        public 
        validAddr(spender) 
        returns (bool) 
    {
        _userAccounts[msg.sender].allowed[spender] = amount;
        emit Approval(msg.sender, spender, amount);
        return true;
    }

    // 查询授权剩余额度
    function allowance(address owner, address spender) 
        public 
        view 
        validAddr(owner) 
        validAddr(spender) 
        returns (uint256) 
    {
        return _userAccounts[owner].allowed[spender];
    }

    // 代转账：第三方用授权额度转账（sender→recipient）
    function transferFrom(address sender, address recipient, uint256 amount) 
        public 
        validAddr(sender) 
        validAddr(recipient) 
        sufficientBal(sender, amount) 
        returns (bool) 
    {
        require(_userAccounts[sender].allowed[msg.sender] >= amount, "CZYToken: insufficient allowance");
        
        _userAccounts[sender].balance -= amount;
        _userAccounts[recipient].balance += amount;
        _userAccounts[sender].allowed[msg.sender] -= amount;
        emit Transfer(sender, recipient, amount);
        return true;
    }

    // 铸造代币：向指定地址新增发行
    function mint(address mintTo, uint256 mintAmount) 
        public 
        validAddr(mintTo) 
    {
        _totalTokenSupply += mintAmount;
        _userAccounts[mintTo].balance += mintAmount;
        emit Transfer(address(0), mintTo, mintAmount);
    }
}