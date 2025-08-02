// SPDX-License-Identifier: UNLICENSED
pragma solidity ^0.8.30;

contract SendTransfer {
    
    function withdrawTransfer(address payable _to) public {
        _to.transfer(10); // generates an error if the transfer fails
    }

    function withdrawSend(address payable _to) public {
        bool success = _to.send(10); // returns false if the transfer fails, does not generate an error
        require(success, "Send failed"); // we can handle the failure manually
    }
}

contract ReceiverNoAction {
    function balance() public view returns (uint) {
        return address(this).balance;
    }

    receive() external payable {} // This function is called when the contract receives Ether but does not perform any action
}

contract ReceiverAction {

    uint256 public balanceReceived;
    receive() external payable { // This function is called when the contract receives Ether and performs an action (saving the balance)
        balanceReceived += msg.value;
    }

    function balance() public view returns (uint256) {
        return balanceReceived;
    }
}

