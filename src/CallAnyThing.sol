// SPDX-License-Identifier: MIT
pragma solidity ^0.8.30;

//* Para llamar a una función usando solo el campo de datos de la llamada, necesitamos codificar:
//* El nombre de la función
//* Los parámetros que queremos añadir
//* A nivel binario

//* Ahora, cada contrato asigna a cada función un ID de función. Esto se conoce como el "function selector".
//* El "function selector" son los primeros 4 bytes de la firma de la función.
//* La "function signature" es un string que define el nombre y los parámetros de la función.
//* Veamos esto

//* function selector
// 0xa9059cbb
//* function signature
// "transfer(address,uint256)

//* el "selector function" es como un puntero o un identificador de functions, se obtiene de varias maneras
//* 1. codificar el signature de la function y toma los primeros 4 bytes


contract CallAnyThing {
    address public s_someAdress;
    uint256 public s_someAmount;

    function transfer(address to, uint256 amount) public {
        s_someAdress = to;
        s_someAmount = amount;
    }

    function getSelector()public pure returns (bytes4) {
        return bytes4(keccak256(bytes("transfer(address,uint256)")));
    } //* 0xa9059cbb

    // nos va dar todos los datos que nesecitamos para llenar los campos de nuestra transaction enviar este contrato
    function getDataToCallTransfer(address to, uint256 amount) public pure returns (bytes memory) {
        return abi.encodeWithSelector( getSelector(), to, amount);
    } // 0xa9059cbb00000000000000000000000026a77595aa80350af52a14116e197e53b8b926010000000000000000000000000000000000000000000000000000000000000309
    // esto son los datos codificados en binario para llamar la funtion de transferencia

    function callTransferFunctionDirectly(address to, uint256 amount) public returns (bytes4, bool) {
        bytes memory dataCallTransfer = getDataToCallTransfer(to, amount);
        (bool success, bytes memory data) = address(this).call(dataCallTransfer);
        return ( bytes4(data), success );
    } // llama la funtion tranfer directamente sin necesidad de usar el nombre de la function

    function callTransferFunctionDirectlySignature(address to, uint256 amount) public returns (bytes4, bool) {
        bytes memory dataCallTransfer = abi.encodeWithSignature("transfer(address,uint256)", to, amount);
        (bool success, bytes memory data) = address(this).call(dataCallTransfer);
        return ( bytes4(data), success );
    } // llama la funtion tranfer directamente sin necesidad de usar el nombre de la function


    // hay muchas formas diferentes de obtener el function selector
    // We can also get a function selector from data sent into the call
    function getSelectorTwo() public view returns (bytes4 selector) {
        bytes memory functionCallData = abi.encodeWithSignature(
            "transfer(address,uint256)",
            address(this),
            123
        );
        selector = bytes4(
            bytes.concat(
                functionCallData[0],
                functionCallData[1],
                functionCallData[2],
                functionCallData[3]
            )
        );
    }

    // ================================. Another way to get data (hard coded) ================================

    
    function getCallData() public view returns (bytes memory) {
        return abi.encodeWithSignature("transfer(address,uint256)", address(this), 123);
    }

    // Pass this:
    // 0xa9059cbb000000000000000000000000d7acd2a9fd159e69bb102a1ca21c9a3e3a5f771b000000000000000000000000000000000000000000000000000000000000007b
    // This is output of `getCallData()`
    // This is another low level way to get function selector using assembly
    // You can actually write code that resembles the opcodes using the assembly keyword!
    // This in-line assembly is called "Yul"
    // It's a best practice to use it as little as possible - only when you need to do something very VERY specific
    function getSelectorThree(bytes calldata functionCallData)
        public
        pure
        returns (bytes4 selector)
    {
        // offset is a special attribute of calldata
        assembly {
            selector := calldataload(functionCallData.offset)
        }
    }

    // Another way to get your selector with the "this" keyword
    function getSelectorFour() public pure returns (bytes4 selector) {
        return this.transfer.selector;
    }

    // Just a function that gets the signature
    function getSignatureOne() public pure returns (string memory) {
        return "transfer(address,uint256)";
    }
}


contract CallFunctionWithoutContract {
    address public s_selectorsAndSignaturesAddress;

    constructor(address selectorsAndSignaturesAddress) {
        s_selectorsAndSignaturesAddress = selectorsAndSignaturesAddress;
    }

    // pass in 0xa9059cbb000000000000000000000000d7acd2a9fd159e69bb102a1ca21c9a3e3a5f771b000000000000000000000000000000000000000000000000000000000000007b
    // you could use this to change state
    function callFunctionDirectly(bytes calldata callData) public returns (bytes4, bool) {
        (bool success, bytes memory returnData) = s_selectorsAndSignaturesAddress.call(
            abi.encodeWithSignature("getSelectorThree(bytes)", callData)
        );
        return (bytes4(returnData), success);
    }

    // with a staticcall, we can have this be a view function!
    function staticCallFunctionDirectly() public view returns (bytes4, bool) {
        (bool success, bytes memory returnData) = s_selectorsAndSignaturesAddress.staticcall(
            abi.encodeWithSignature("getSelectorOne()")
        );
        return (bytes4(returnData), success);
    }

    function callTransferFunctionDirectlyThree(address someAddress, uint256 amount)
        public
        returns (bytes4, bool)
    {
        (bool success, bytes memory returnData) = s_selectorsAndSignaturesAddress.call(
            abi.encodeWithSignature("transfer(address,uint256)", someAddress, amount)
        );
        return (bytes4(returnData), success);
    }
}

// verificar una transaction
// 1. check the address (read the function)
// 2. check the function selector
// 3. Decode the calldata (check the parameters)


//*=== cast sig "transferFrom(address,address,uint256)"