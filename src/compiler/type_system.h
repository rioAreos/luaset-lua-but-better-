// Type System for Luxe
#ifndef LUXE_TYPE_SYSTEM_H
#define LUXE_TYPE_SYSTEM_H

#include <string>
#include <vector>
#include <memory>
#include <unordered_map>

namespace luxe::compiler {

enum class TypeKind {
    INT, FLOAT, BOOL, STRING, VOID, POINTER, ARRAY, FUNCTION, STRUCT, CLASS
};

class Type {
public:
    TypeKind kind;
    std::string name;
    
    Type(TypeKind k, const std::string& n) : kind(k), name(n) {}
    virtual ~Type() = default;
    
    virtual std::string to_string() const { return name; }
    virtual bool equals(const Type& other) const { return kind == other.kind; }
};

class IntType : public Type {
public:
    int bits;
    bool is_signed;
    
    IntType(int b, bool s) : Type(TypeKind::INT, s ? "i" + std::to_string(b) : "u" + std::to_string(b)), 
                             bits(b), is_signed(s) {}
};

class FloatType : public Type {
public:
    FloatType() : Type(TypeKind::FLOAT, "f64") {}
};

class BoolType : public Type {
public:
    BoolType() : Type(TypeKind::BOOL, "bool") {}
};

class StringType : public Type {
public:
    StringType() : Type(TypeKind::STRING, "string") {}
};

class VoidType : public Type {
public:
    VoidType() : Type(TypeKind::VOID, "void") {}
};

class PointerType : public Type {
public:
    std::shared_ptr<Type> base;
    
    PointerType(std::shared_ptr<Type> b) 
        : Type(TypeKind::POINTER, b->to_string() + "*"), base(b) {}
};

class ArrayType : public Type {
public:
    std::shared_ptr<Type> element;
    size_t size;
    
    ArrayType(std::shared_ptr<Type> e, size_t s) 
        : Type(TypeKind::ARRAY, "[" + std::to_string(s) + "]" + e->to_string()), 
          element(e), size(s) {}
};

class FunctionType : public Type {
public:
    std::vector<std::shared_ptr<Type>> params;
    std::shared_ptr<Type> return_type;
    
    FunctionType(std::vector<std::shared_ptr<Type>> p, std::shared_ptr<Type> r)
        : Type(TypeKind::FUNCTION, "fn"), params(p), return_type(r) {}
};

class StructType : public Type {
public:
    std::unordered_map<std::string, std::shared_ptr<Type>> fields;
    
    StructType(const std::string& n) : Type(TypeKind::STRUCT, n) {}
    
    void add_field(const std::string& name, std::shared_ptr<Type> type) {
        fields[name] = type;
    }
};

class TypeChecker {
private:
    std::unordered_map<std::string, std::shared_ptr<Type>> type_map;
    
public:
    TypeChecker();
    
    std::shared_ptr<Type> get_type(const std::string& name);
    void register_type(const std::string& name, std::shared_ptr<Type> type);
    bool check_compatibility(const Type& from, const Type& to);
    std::shared_ptr<Type> infer_type(const class Expression* expr);
};

} // namespace luxe::compiler

#endif
