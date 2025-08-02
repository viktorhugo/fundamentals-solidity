// SPDX-License-Identifier: MIT
pragma solidity ^0.8.30;

// ENVIAR DE MANERA GENERICA DE DOS MANERAS DIFERENTES

contract ContractCallOne {
    mapping(address => uint) public addressBalances;
    
    function deposit() public payable {
        require(msg.value > 0, "Deposit amount must be greater than zero");
        addressBalances[msg.sender] += msg.value;
    }

    receive() external payable {
        require(msg.value > 0, "Deposit amount must be greater than zero");
        deposit();
    }
}

contract ContractCallTwo {
    receive() external payable {}

    function depositOnContractOne(address _contractOne, uint256 _value) public  {
        // Ensure the contract has enough balance to send the transaction
        // bytes memory payload = abi.encodeWithSignature("deposit()"); // for calling the deposit function directly
        // (bool success, ) =_contractOne.call{value: _value, gas: 100000}(payload);
        (bool success, ) =_contractOne.call{value: _value, gas: 100000}("");  // for calling the receive function
        require(success, "Call to deposit failed");
    }
}

contract ContractCallThree {
    mapping(address => uint) public addressBalances;
    
    function deposit() public payable {
        require(msg.value > 0, "Deposit amount must be greater than zero");
        addressBalances[msg.sender] += msg.value;
    }

}

contract ContractCallFour {
    receive() external payable {}

    function depositOnContractOne(address _contractOne, uint256 _value) public  {
        
        ContractCallThree contractCallThree = ContractCallThree(_contractOne);
        contractCallThree.deposit{value: _value, gas: 100000}();
    }
}