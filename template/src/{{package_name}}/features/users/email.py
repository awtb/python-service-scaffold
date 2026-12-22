class Email:
    @staticmethod
    def canonical(raw: str) -> str:
        return raw.strip().lower()
