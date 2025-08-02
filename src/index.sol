// SPDX-License-Identifier: MIT
pragma solidity ^0.8.30;

contract Index {


    assert(condition); // validar que un estado es verdadero en 
    require(condition); // validar que una entrada del usuario es verdadera
    revert(); // revertir la transacción y devolver el gas restante



    try contract.functionCall() returns (bytes memory data) {
        // manejar el caso exitoso
    } catch Error(string memory reason) {
        // manejar el error con un mensaje específico
    } catch (bytes memory lowLevelData) {
        // manejar el error de bajo nivel
    } catch Panic(uint errorCode) {
        // manejar un pánico específico
    } catch (bytes memory lowLevelData) {
        // manejar cualquier otro error
    }

    External Owned Account (EOA): Una cuenta controlada por una clave privada
    Contract Owned Account (COA): Una cuenta controlada por un contrato
    // una EOA puede crear un contrato
    // un COA NO puede llamar a una EOA
    // un COA puede llamar a otro COA 

}