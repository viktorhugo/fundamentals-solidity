// SPDX-License-Identifier: UNLICENSED
pragma solidity ^0.8.30;

contract StructMaps {

    enum TransactionType { Deposit, Withdrawal, Transfer, Purchase, Sale, Refund }
    TransactionType public transactionType;

    struct Transaction {
        uint amount;
        uint timestamp;
    }
    struct Balance {
        uint totalBalance;
        uint numDeposits;
        TransactionType transactionType;
        string email;
        mapping(uint => Transaction) deposits;
        uint numWithdrawals;
        mapping(uint => Transaction) withdrawals;
    }

    mapping(address => Balance) public balances;

    function depositMoney(string memory _email) public payable {

        require(msg.value > 0, "Deposit amount must be greater than zero");
        balances[msg.sender].totalBalance += msg.value;
        transactionType = TransactionType.Deposit;
        // when a deposit is made, we create a new transaction
        Transaction memory depositTransaction = Transaction(msg.value, block.timestamp);
        balances[msg.sender].numDeposits++;
        balances[msg.sender].email = _email;
        uint depositNum = balances[msg.sender].numDeposits;
        balances[msg.sender].deposits[depositNum] = depositTransaction;
    }

    function withdrawMoney(address payable _to, uint _amount ) public {

        require(balances[msg.sender].totalBalance >= _amount, "Insufficient balance");
        balances[msg.sender].totalBalance -= _amount;
        balances[msg.sender].numWithdrawals++;
        transactionType = TransactionType.Withdrawal;
        // when a withdrawal is made, we create a new transaction
        Transaction memory withdrawalTransaction = Transaction(_amount, block.timestamp);
        uint withdrawalNum = balances[msg.sender].numWithdrawals;
        balances[msg.sender].withdrawals[withdrawalNum] = withdrawalTransaction;
        payable(_to).transfer(_amount);
    }

    function getDeposit(address _from, uint _numDeposit) public view returns (Transaction memory) {
        return balances[_from].deposits[_numDeposit];
    }
}
